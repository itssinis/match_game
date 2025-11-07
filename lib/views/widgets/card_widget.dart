import 'package:flutter/material.dart';
import '../../models/card_model.dart';

/// Widget que representa una carta individual del juego
class CardWidget extends StatefulWidget {
  final CardModel card;
  final VoidCallback onTap;
  final double size;

  const CardWidget({
    super.key,
    required this.card,
    required this.onTap,
    this.size = 80,
  });

  @override
  State<CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<CardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    // Si la carta ya está volteada al inicio, mostrarla
    if (widget.card.isFlipped || widget.card.isMatched) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(CardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Animar cuando cambia el estado de la carta
    if (widget.card.isFlipped != oldWidget.card.isFlipped ||
        widget.card.isMatched != oldWidget.card.isMatched) {
      if (widget.card.isFlipped || widget.card.isMatched) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.card.isFlipped || widget.card.isMatched
          ? null
          : widget.onTap,
      child: AnimatedBuilder(
        animation: _flipAnimation,
        builder: (context, child) {
          final angle = _flipAnimation.value * 3.14159; // π radianes = 180°
          final isBack = angle < 1.5708; // π/2 radianes = 90°

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // Perspectiva
              ..rotateY(angle),
            child: isBack ? _buildCardBack() : _buildCardFront(),
          );
        },
      ),
    );
  }

  /// Construye la parte trasera de la carta (oculta)
  Widget _buildCardBack() {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.deepPurple.shade400,
            Colors.deepPurple.shade700,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.question_mark,
          color: Colors.white.withValues(alpha: 0.3),
          size: widget.size * 0.5,
        ),
      ),
    );
  }

  /// Construye la parte frontal de la carta (visible)
  Widget _buildCardFront() {
    final isMatched = widget.card.isMatched;

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(3.14159), // Voltear horizontalmente
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: isMatched ? Colors.green.shade100 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isMatched ? Colors.green : Colors.deepPurple.shade200,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: (isMatched ? Colors.green : Colors.deepPurple)
                  .withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            widget.card.value,
            style: TextStyle(
              fontSize: widget.size * 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
