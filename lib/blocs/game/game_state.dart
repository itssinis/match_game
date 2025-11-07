import 'package:equatable/equatable.dart';
import '../../models/card_model.dart';
import '../../models/game_difficulty.dart';

/// Clase base abstracta para todos los estados del juego
abstract class GameState extends Equatable {
  const GameState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial antes de comenzar el juego
class GameInitialState extends GameState {
  const GameInitialState();

  @override
  String toString() => 'GameInitialState()';
}

/// Estado de carga al preparar el juego
class GameLoadingState extends GameState {
  const GameLoadingState();

  @override
  String toString() => 'GameLoadingState()';
}

/// Estado activo del juego con todos los datos
class GamePlayingState extends GameState {
  final List<CardModel> cards;
  final int moves;
  final int pairsFound;
  final int timeElapsed;
  final GameDifficulty difficulty;
  final int totalPairs;

  const GamePlayingState({
    required this.cards,
    required this.moves,
    required this.pairsFound,
    required this.timeElapsed,
    required this.difficulty,
    required this.totalPairs,
  });

  /// Crea una copia del estado con los campos modificados
  GamePlayingState copyWith({
    List<CardModel>? cards,
    int? moves,
    int? pairsFound,
    int? timeElapsed,
    GameDifficulty? difficulty,
    int? totalPairs,
  }) {
    return GamePlayingState(
      cards: cards ?? this.cards,
      moves: moves ?? this.moves,
      pairsFound: pairsFound ?? this.pairsFound,
      timeElapsed: timeElapsed ?? this.timeElapsed,
      difficulty: difficulty ?? this.difficulty,
      totalPairs: totalPairs ?? this.totalPairs,
    );
  }

  /// Retorna las cartas actualmente volteadas (sin emparejar)
  List<CardModel> get flippedCards {
    return cards.where((card) => card.isFlipped && !card.isMatched).toList();
  }

  @override
  List<Object?> get props => [
        cards,
        moves,
        pairsFound,
        timeElapsed,
        difficulty,
        totalPairs,
      ];

  @override
  String toString() =>
      'GamePlayingState(cards: ${cards.length}, moves: $moves, pairsFound: $pairsFound, timeElapsed: $timeElapsed, difficulty: $difficulty)';
}

/// Estado de juego pausado
class GamePausedState extends GameState {
  final GamePlayingState previousState;

  const GamePausedState(this.previousState);

  @override
  List<Object?> get props => [previousState];

  @override
  String toString() => 'GamePausedState(previousState: $previousState)';
}

/// Estado de juego completado con estadísticas finales
class GameCompletedState extends GameState {
  final int totalMoves;
  final int totalTime;
  final int score;
  final GameDifficulty difficulty;

  const GameCompletedState({
    required this.totalMoves,
    required this.totalTime,
    required this.score,
    required this.difficulty,
  });

  @override
  List<Object?> get props => [totalMoves, totalTime, score, difficulty];

  @override
  String toString() =>
      'GameCompletedState(totalMoves: $totalMoves, totalTime: $totalTime, score: $score, difficulty: $difficulty)';
}

/// Estado de error con mensaje
class GameErrorState extends GameState {
  final String message;

  const GameErrorState(this.message);

  @override
  List<Object?> get props => [message];

  @override
  String toString() => 'GameErrorState(message: $message)';
}
