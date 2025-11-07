import 'package:flutter_test/flutter_test.dart';
import 'package:match_game/services/game_service.dart';
import 'package:match_game/models/game_difficulty.dart';

void main() {
  group('GameService Tests', () {
    late GameService gameService;

    setUp(() {
      gameService = GameService();
    });

    test('generateCards debe crear el número correcto de cartas', () {
      final easyCards = gameService.generateCards(GameDifficulty.easy);
      final mediumCards = gameService.generateCards(GameDifficulty.medium);

      expect(easyCards.length, 16);
      expect(mediumCards.length, 36);
    });

    test('generateCards debe crear pares de cartas', () {
      final cards = gameService.generateCards(GameDifficulty.easy);

      // Agrupar por valor
      final valueGroups = <String, int>{};
      for (final card in cards) {
        valueGroups[card.value] = (valueGroups[card.value] ?? 0) + 1;
      }

      // Cada valor debe aparecer exactamente 2 veces
      for (final count in valueGroups.values) {
        expect(count, 2);
      }
    });

    test('calculateFinalScore debe retornar puntaje positivo', () {
      final score = gameService.calculateFinalScore(
        difficulty: GameDifficulty.easy,
        moves: 20,
        timeElapsed: 60,
      );

      expect(score, greaterThan(0));
    });

    test('calculateFinalScore debe decrementar con más movimientos', () {
      final scoreLowMoves = gameService.calculateFinalScore(
        difficulty: GameDifficulty.easy,
        moves: 10,
        timeElapsed: 60,
      );

      final scoreHighMoves = gameService.calculateFinalScore(
        difficulty: GameDifficulty.easy,
        moves: 50,
        timeElapsed: 60,
      );

      expect(scoreLowMoves, greaterThan(scoreHighMoves));
    });

    test('formatTime debe formatear segundos correctamente', () {
      expect(gameService.formatTime(0), '00:00');
      expect(gameService.formatTime(59), '00:59');
      expect(gameService.formatTime(60), '01:00');
      expect(gameService.formatTime(125), '02:05');
    });
  });
}
