import 'package:flutter_test/flutter_test.dart';
import 'package:match_game/models/card_model.dart';

void main() {
  group('CardModel Tests', () {
    test('CardModel debe crear una carta correctamente', () {
      final card = CardModel(
        id: '1',
        value: '🎮',
        index: 0,
      );

      expect(card.id, '1');
      expect(card.value, '🎮');
      expect(card.index, 0);
      expect(card.isFlipped, false);
      expect(card.isMatched, false);
    });

    test('copyWith debe actualizar propiedades correctamente', () {
      final card = CardModel(
        id: '1',
        value: '🎮',
        index: 0,
      );

      final flippedCard = card.copyWith(isFlipped: true);

      expect(flippedCard.isFlipped, true);
      expect(flippedCard.id, '1');
      expect(flippedCard.value, '🎮');
    });

    test('Dos cartas con mismos valores deben ser iguales (Equatable)', () {
      final card1 = CardModel(
        id: '1',
        value: '🎮',
        index: 0,
        isFlipped: true,
      );

      final card2 = CardModel(
        id: '1',
        value: '🎮',
        index: 0,
        isFlipped: true,
      );

      expect(card1, equals(card2));
    });
  });
}
