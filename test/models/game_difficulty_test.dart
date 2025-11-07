import 'package:flutter_test/flutter_test.dart';
import 'package:match_game/models/game_difficulty.dart';

void main() {
  group('GameDifficulty Tests', () {
    test('Easy difficulty debe tener 4x4 grid', () {
      expect(GameDifficulty.easy.gridColumns, 4);
      expect(GameDifficulty.easy.pairCount, 8);
      expect(GameDifficulty.easy.cardCount, 16);
    });

    test('Medium difficulty debe tener 6x6 grid', () {
      expect(GameDifficulty.medium.gridColumns, 6);
      expect(GameDifficulty.medium.pairCount, 18);
      expect(GameDifficulty.medium.cardCount, 36);
    });

    test('displayName debe ser correcto', () {
      expect(GameDifficulty.easy.displayName, 'Fácil (4x4)');
      expect(GameDifficulty.medium.displayName, 'Medio (6x6)');
    });

    test('basePoints debe ser mayor para dificultad mayor', () {
      expect(GameDifficulty.medium.basePoints, greaterThan(GameDifficulty.easy.basePoints));
    });
  });
}
