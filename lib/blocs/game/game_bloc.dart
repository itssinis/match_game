import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/card_model.dart';
import '../../models/game_difficulty.dart';
import '../../services/game_service.dart';
import '../../services/storage_service.dart';
import '../../services/firestore_service.dart';
import 'game_event.dart';
import 'game_state.dart';

/// BLoC que gestiona toda la lógica del juego de memoria
class GameBloc extends Bloc<GameEvent, GameState> {
  final GameService _gameService;
  final StorageService _storageService;
  final FirestoreService _firestoreService;
  Timer? _timer;
  bool _timerStarted = false;

  GameBloc({
    GameService? gameService,
    required StorageService storageService,
    FirestoreService? firestoreService,
  })  : _gameService = gameService ?? GameService(),
        _storageService = storageService,
        _firestoreService = firestoreService ?? FirestoreService(),
        super(const GameInitialState()) {
    // Registrar manejadores de eventos
    on<StartNewGameEvent>(_onStartNewGame);
    on<FlipCardEvent>(_onFlipCard);
    on<CheckMatchEvent>(_onCheckMatch);
    on<ResetFlippedCardsEvent>(_onResetFlippedCards);
    on<UpdateTimerEvent>(_onUpdateTimer);
    on<RestartGameEvent>(_onRestartGame);
    on<ChangeDifficultyEvent>(_onChangeDifficulty);
    on<PauseGameEvent>(_onPauseGame);
    on<ResumeGameEvent>(_onResumeGame);
  }

  /// Maneja el evento de iniciar un nuevo juego
  Future<void> _onStartNewGame(
    StartNewGameEvent event,
    Emitter<GameState> emit,
  ) async {
    try {
      emit(const GameLoadingState());

      // Simular pequeña carga para suavizar la transición
      await Future.delayed(const Duration(milliseconds: 300));

      // Generar cartas
      final cards = _gameService.generateCards(event.difficulty);

      // Reiniciar timer
      _stopTimer();
      _timerStarted = false;

      emit(GamePlayingState(
        cards: cards,
        moves: 0,
        pairsFound: 0,
        timeElapsed: 0,
        difficulty: event.difficulty,
        totalPairs: event.difficulty.pairCount,
      ));
    } catch (e) {
      emit(GameErrorState('Error al iniciar el juego: $e'));
    }
  }

  /// Maneja el evento de voltear una carta
  Future<void> _onFlipCard(
    FlipCardEvent event,
    Emitter<GameState> emit,
  ) async {
    if (state is! GamePlayingState) return;

    final currentState = state as GamePlayingState;
    final flippedCards = currentState.flippedCards;

    // Validar que se puede voltear la carta
    if (flippedCards.length >= 2) return;

    final cardToFlip = currentState.cards[event.cardIndex];

    // Validar usando el servicio
    if (!_gameService.canFlipCard(
      card: cardToFlip,
      currentFlippedCount: flippedCards.length,
    )) {
      return;
    }

    // Iniciar timer en el primer movimiento
    if (!_timerStarted) {
      _startTimer();
      _timerStarted = true;
    }

    // Voltear la carta
    final updatedCards = List<CardModel>.from(currentState.cards);
    updatedCards[event.cardIndex] = cardToFlip.copyWith(isFlipped: true);

    emit(currentState.copyWith(cards: updatedCards));

    // Guardar estado en SESSION STORAGE
    await _saveSessionState(currentState.copyWith(cards: updatedCards));

    // Si ya hay dos cartas volteadas, verificar match
    final newFlippedCards =
        updatedCards.where((card) => card.isFlipped && !card.isMatched).toList();

    if (newFlippedCards.length == 2) {
      // Esperar un momento antes de verificar
      await Future.delayed(const Duration(milliseconds: 600));
      add(const CheckMatchEvent());
    }
  }

  /// Maneja el evento de verificar si hay match
  Future<void> _onCheckMatch(
    CheckMatchEvent event,
    Emitter<GameState> emit,
  ) async {
    if (state is! GamePlayingState) return;

    final currentState = state as GamePlayingState;
    final flippedCards = currentState.flippedCards;

    if (flippedCards.length != 2) return;

    final card1 = flippedCards[0];
    final card2 = flippedCards[1];

    // Incrementar movimientos
    final newMoves = currentState.moves + 1;

    // Verificar si las cartas coinciden
    if (_gameService.cardsMatch(card1, card2)) {
      // ¡Match encontrado!
      final updatedCards = currentState.cards.map((card) {
        if (card.id == card1.id || card.id == card2.id) {
          return card.copyWith(isMatched: true);
        }
        return card;
      }).toList();

      final newPairsFound = currentState.pairsFound + 1;

      emit(currentState.copyWith(
        cards: updatedCards,
        moves: newMoves,
        pairsFound: newPairsFound,
      ));

      // Verificar si el juego ha terminado
      if (newPairsFound == currentState.totalPairs) {
        _stopTimer();
        
        final score = _gameService.calculateFinalScore(
          difficulty: currentState.difficulty,
          moves: newMoves,
          timeElapsed: currentState.timeElapsed,
        );

        // Guardar estadísticas en LOCAL STORAGE
        await _storageService.saveBestScore(currentState.difficulty, score);
        await _storageService.saveGameStats(
          moves: newMoves,
          time: currentState.timeElapsed,
        );
        
        // Limpiar SESSION STORAGE al completar
        await _storageService.clearSessionGameState();

        // Guardar en FIREBASE (si el usuario está autenticado)
        final user = FirebaseAuth.instance.currentUser;
        if (user != null && !user.isAnonymous) {
          try {
            await _firestoreService.saveScore(
              userId: user.uid,
              userName: user.displayName ?? 'Jugador',
              difficulty: currentState.difficulty,
              score: score,
              moves: newMoves,
              time: currentState.timeElapsed,
            );
          } catch (e) {
            // Si falla Firebase, continuamos (ya está guardado localmente)
            // ignore: avoid_print
            print('Error al sincronizar con Firebase: $e');
          }
        }

        emit(GameCompletedState(
          totalMoves: newMoves,
          totalTime: currentState.timeElapsed,
          score: score,
          difficulty: currentState.difficulty,
        ));
      }
    } else {
      // No hay match, actualizar solo los movimientos
      emit(currentState.copyWith(moves: newMoves));
      
      // Esperar un momento antes de voltear las cartas
      await Future.delayed(const Duration(milliseconds: 800));
      add(const ResetFlippedCardsEvent());
    }
  }

  /// Maneja el evento de voltear las cartas que no coinciden
  void _onResetFlippedCards(
    ResetFlippedCardsEvent event,
    Emitter<GameState> emit,
  ) {
    if (state is! GamePlayingState) return;

    final currentState = state as GamePlayingState;

    // Voltear de nuevo las cartas que no tienen match
    final updatedCards = currentState.cards.map((card) {
      if (card.isFlipped && !card.isMatched) {
        return card.copyWith(isFlipped: false);
      }
      return card;
    }).toList();

    emit(currentState.copyWith(cards: updatedCards));
  }

  /// Maneja el evento de actualizar el temporizador
  void _onUpdateTimer(
    UpdateTimerEvent event,
    Emitter<GameState> emit,
  ) {
    if (state is! GamePlayingState) return;

    final currentState = state as GamePlayingState;
    emit(currentState.copyWith(timeElapsed: currentState.timeElapsed + 1));
  }

  /// Maneja el evento de reiniciar el juego
  void _onRestartGame(
    RestartGameEvent event,
    Emitter<GameState> emit,
  ) {
    if (state is GamePlayingState) {
      final currentState = state as GamePlayingState;
      add(StartNewGameEvent(currentState.difficulty));
    } else if (state is GameCompletedState) {
      final completedState = state as GameCompletedState;
      add(StartNewGameEvent(completedState.difficulty));
    }
  }

  /// Maneja el evento de cambiar dificultad
  void _onChangeDifficulty(
    ChangeDifficultyEvent event,
    Emitter<GameState> emit,
  ) {
    add(StartNewGameEvent(event.difficulty));
  }

  /// Maneja el evento de pausar el juego
  void _onPauseGame(
    PauseGameEvent event,
    Emitter<GameState> emit,
  ) {
    if (state is GamePlayingState) {
      _stopTimer();
      emit(GamePausedState(state as GamePlayingState));
    }
  }

  /// Maneja el evento de reanudar el juego
  void _onResumeGame(
    ResumeGameEvent event,
    Emitter<GameState> emit,
  ) {
    if (state is GamePausedState) {
      final pausedState = state as GamePausedState;
      emit(pausedState.previousState);
      if (_timerStarted) {
        _startTimer();
      }
    }
  }

  /// Inicia el temporizador
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const UpdateTimerEvent());
    });
  }

  /// Detiene el temporizador
  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Guarda el estado actual en SESSION STORAGE
  Future<void> _saveSessionState(GamePlayingState state) async {
    await _storageService.saveSessionGameState(
      cardIds: state.cards.map((c) => c.id).toList(),
      flippedStates: state.cards.map((c) => c.isFlipped).toList(),
      matchedStates: state.cards.map((c) => c.isMatched).toList(),
      moves: state.moves,
      pairsFound: state.pairsFound,
      timeElapsed: state.timeElapsed,
      difficulty: state.difficulty.name,
    );
  }

  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }
}
