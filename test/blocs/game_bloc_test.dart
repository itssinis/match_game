import 'package:flutter_test/flutter_test.dart';
import 'package:match_game/blocs/game/game_event.dart';
import 'package:match_game/blocs/game/game_state.dart';
import 'package:match_game/models/game_difficulty.dart';

void main() {
  group('GameBloc Events y States', () {
    test('StartNewGameEvent debe tener dificultad', () {
      final event = StartNewGameEvent(GameDifficulty.easy);
      expect(event.difficulty, GameDifficulty.easy);
    });

    test('GameInitialState debe ser correcto', () {
      final state = GameInitialState();
      expect(state, isA<GameState>());
      expect(state, isA<GameInitialState>());
    });

    test('GamePlayingState debe tener propiedades correctas', () {
      final state = GamePlayingState(
        cards: [],
        difficulty: GameDifficulty.easy,
        moves: 10,
        pairsFound: 3,
        timeElapsed: 60,
        totalPairs: 8,
      );

      expect(state.moves, 10);
      expect(state.pairsFound, 3);
      expect(state.timeElapsed, 60);
      expect(state.difficulty, GameDifficulty.easy);
      expect(state.totalPairs, 8);
    });
  });
}
