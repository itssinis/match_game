// Pruebas básicas de widgets para Memory Match Game

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:match_game/models/card_model.dart';
import 'package:match_game/views/widgets/card_widget.dart';

void main() {
  group('Widget Tests', () {
    testWidgets('CardWidget debe mostrar carta volteada', (WidgetTester tester) async {
      final card = CardModel(
        id: '1',
        value: '🎮',
        index: 0,
        isFlipped: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CardWidget(
              card: card,
              onTap: () {},
            ),
          ),
        ),
      );

      // Verificar que la carta se renderiza
      expect(find.byType(CardWidget), findsOneWidget);
    });

    testWidgets('CardWidget debe responder a tap cuando no está emparejada', (WidgetTester tester) async {
      final card = CardModel(
        id: '1',
        value: '🎮',
        index: 0,
      );

      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CardWidget(
              card: card,
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CardWidget));
      await tester.pump();

      expect(tapped, true);
    });
  });
}
