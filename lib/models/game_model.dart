import 'package:equatable/equatable.dart';
import 'card_model.dart';
import 'game_difficulty.dart';

/// Modelo que representa el estado completo del juego
class GameModel extends Equatable {
  /// Lista de todas las cartas del juego
  final List<CardModel> cards;

  /// Nivel de dificultad actual
  final GameDifficulty difficulty;

  /// Contador de movimientos realizados
  final int moves;

  /// Número de pares encontrados
  final int pairsFound;

  /// Tiempo transcurrido en segundos
  final int timeElapsed;

  /// Indica si el juego ha terminado
  final bool isGameComplete;

  /// Puntuación del jugador
  final int score;

  const GameModel({
    required this.cards,
    required this.difficulty,
    this.moves = 0,
    this.pairsFound = 0,
    this.timeElapsed = 0,
    this.isGameComplete = false,
    this.score = 0,
  });

  /// Crea una copia del juego con los campos modificados
  GameModel copyWith({
    List<CardModel>? cards,
    GameDifficulty? difficulty,
    int? moves,
    int? pairsFound,
    int? timeElapsed,
    bool? isGameComplete,
    int? score,
  }) {
    return GameModel(
      cards: cards ?? this.cards,
      difficulty: difficulty ?? this.difficulty,
      moves: moves ?? this.moves,
      pairsFound: pairsFound ?? this.pairsFound,
      timeElapsed: timeElapsed ?? this.timeElapsed,
      isGameComplete: isGameComplete ?? this.isGameComplete,
      score: score ?? this.score,
    );
  }

  /// Calcula la puntuación basada en el tiempo y movimientos
  int calculateScore() {
    final basePoints = difficulty.basePoints;
    final timeBonus = (300 - timeElapsed).clamp(0, 300); // Bonus por tiempo (max 5 min)
    final movePenalty = moves * 10;
    final finalScore = (basePoints + timeBonus - movePenalty).clamp(0, 999999);
    return finalScore;
  }

  /// Retorna el total de pares necesarios
  int get totalPairs => difficulty.pairCount;

  /// Retorna las cartas actualmente volteadas
  List<CardModel> get flippedCards {
    return cards.where((card) => card.isFlipped && !card.isMatched).toList();
  }

  @override
  List<Object?> get props => [
        cards,
        difficulty,
        moves,
        pairsFound,
        timeElapsed,
        isGameComplete,
        score,
      ];

  @override
  String toString() {
    return 'GameModel(cards: ${cards.length}, difficulty: $difficulty, moves: $moves, pairsFound: $pairsFound, timeElapsed: $timeElapsed, isGameComplete: $isGameComplete, score: $score)';
  }
}
