import 'package:flutter/material.dart';
import '../models/game_difficulty.dart';
import '../services/game_service.dart';

/// Diálogo que se muestra al completar el juego
class GameCompleteDialog extends StatelessWidget {
  final int totalMoves;
  final int totalTime;
  final int score;
  final GameDifficulty difficulty;
  final VoidCallback onPlayAgain;
  final VoidCallback onChangeDifficulty;

  const GameCompleteDialog({
    super.key,
    required this.totalMoves,
    required this.totalTime,
    required this.score,
    required this.difficulty,
    required this.onPlayAgain,
    required this.onChangeDifficulty,
  });

  @override
  Widget build(BuildContext context) {
    final gameService = GameService();
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.deepPurple.shade400,
              Colors.deepPurple.shade700,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icono de victoria
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.emoji_events,
                color: Colors.amber,
                size: 64,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Título
            const Text(
              '¡Felicitaciones!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Has completado el nivel ${difficulty.displayName}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Estadísticas
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildStatRow(
                    icon: Icons.stars,
                    label: 'Puntuación',
                    value: score.toString(),
                    color: Colors.amber,
                  ),
                  const Divider(color: Colors.white30, height: 24),
                  _buildStatRow(
                    icon: Icons.timer,
                    label: 'Tiempo',
                    value: gameService.formatTime(totalTime),
                    color: Colors.blue.shade200,
                  ),
                  const Divider(color: Colors.white30, height: 24),
                  _buildStatRow(
                    icon: Icons.touch_app,
                    label: 'Movimientos',
                    value: totalMoves.toString(),
                    color: Colors.orange.shade200,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Botones
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onPlayAgain,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Jugar\nde Nuevo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onChangeDifficulty,
                    icon: const Icon(Icons.tune),
                    label: const Text('Cambiar\nDificultad'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Construye una fila de estadística
  Widget _buildStatRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
