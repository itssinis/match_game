import 'dart:math';
import '../models/card_model.dart';
import '../models/game_difficulty.dart';
import '../utils/card_values.dart';

/// Servicio que maneja la lógica de generación y gestión del juego
class GameService {
  final Random _random = Random();

  /// Genera un nuevo conjunto de cartas barajadas según la dificultad
  List<CardModel> generateCards(GameDifficulty difficulty) {
    try {
      final pairCount = difficulty.pairCount;
      final values = getCardValues(pairCount);
      
      // Crear pares de cartas
      final List<CardModel> cards = [];
      int cardIndex = 0;

      for (int i = 0; i < pairCount; i++) {
        final value = values[i];
        
        // Primera carta del par
        cards.add(CardModel(
          id: 'card_${cardIndex}_a',
          value: value,
          index: cardIndex,
        ));
        cardIndex++;

        // Segunda carta del par
        cards.add(CardModel(
          id: 'card_${cardIndex}_b',
          value: value,
          index: cardIndex,
        ));
        cardIndex++;
      }

      // Barajar las cartas
      return shuffleCards(cards);
    } catch (e) {
      throw Exception('Error al generar las cartas: $e');
    }
  }

  /// Baraja una lista de cartas y actualiza sus índices
  List<CardModel> shuffleCards(List<CardModel> cards) {
    final shuffled = List<CardModel>.from(cards);
    
    // Algoritmo de Fisher-Yates para barajar
    for (int i = shuffled.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final temp = shuffled[i];
      shuffled[i] = shuffled[j];
      shuffled[j] = temp;
    }

    // Actualizar índices después de barajar
    return shuffled
        .asMap()
        .entries
        .map((entry) => entry.value.copyWith(index: entry.key))
        .toList();
  }

  /// Verifica si dos cartas son iguales (mismo valor)
  bool cardsMatch(CardModel card1, CardModel card2) {
    return card1.value == card2.value && card1.id != card2.id;
  }

  /// Calcula la puntuación final del juego
  int calculateFinalScore({
    required GameDifficulty difficulty,
    required int moves,
    required int timeElapsed,
  }) {
    final basePoints = difficulty.basePoints;
    
    // Bonus por tiempo escalonado
    int timeBonus = 0;
    if (timeElapsed <= 30) {
      // 30 segundos o menos: 100 puntos
      timeBonus = 100;
    } else if (timeElapsed <= 60) {
      // Entre 31 y 60 segundos: 50 puntos
      timeBonus = 50;
    }
    // Más de 60 segundos: 0 puntos
    
    // Penalización por movimientos (10 puntos por movimiento)
    final movePenalty = moves * 10;
    
    // Calcular puntuación final (mínimo 0)
    final finalScore = (basePoints + timeBonus - movePenalty).clamp(0, 999999);
    
    return finalScore;
  }

  /// Retorna el tiempo en formato MM:SS
  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  /// Valida si se puede voltear una carta
  bool canFlipCard({
    required CardModel card,
    required int currentFlippedCount,
  }) {
    // No se puede voltear si ya está volteada
    if (card.isFlipped) return false;
    
    // No se puede voltear si ya tiene su par encontrado
    if (card.isMatched) return false;
    
    // No se pueden voltear más de 2 cartas a la vez
    if (currentFlippedCount >= 2) return false;
    
    return true;
  }
}
