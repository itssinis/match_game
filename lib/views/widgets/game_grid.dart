import 'package:flutter/material.dart';
import '../../models/card_model.dart';
import '../../models/game_difficulty.dart';
import 'card_widget.dart';

/// Widget que muestra el grid de cartas del juego
class GameGrid extends StatelessWidget {
  final List<CardModel> cards;
  final GameDifficulty difficulty;
  final Function(int) onCardTap;

  const GameGrid({
    Key? key,
    required this.cards,
    required this.difficulty,
    required this.onCardTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final gridColumns = difficulty.gridColumns;
    
    // Calcular tamaño de las cartas basado en el ancho de la pantalla
    final availableWidth = screenSize.width - 48; // Padding reducido
    final cardSize = (availableWidth / gridColumns) - 12; // Más espacio entre cartas
    final clampedCardSize = cardSize.clamp(50.0, 75.0); // Tamaño más pequeño

    return Container(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridColumns,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
          childAspectRatio: 1,
        ),
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final card = cards[index];
          return CardWidget(
            key: ValueKey(card.id),
            card: card,
            size: clampedCardSize,
            onTap: () => onCardTap(index),
          );
        },
      ),
    );
  }
}
