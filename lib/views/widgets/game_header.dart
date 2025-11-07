import 'package:flutter/material.dart';
import '../../services/game_service.dart';

/// Widget que muestra el encabezado del juego con estadísticas
class GameHeader extends StatelessWidget {
  final int moves;
  final int pairsFound;
  final int totalPairs;
  final int timeElapsed;
  final VoidCallback onRestart;

  const GameHeader({
    super.key,
    required this.moves,
    required this.pairsFound,
    required this.totalPairs,
    required this.timeElapsed,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    final gameService = GameService();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Temporizador
                _buildStatCard(
                  icon: Icons.timer,
                  label: 'Tiempo',
                  value: gameService.formatTime(timeElapsed),
                  color: Colors.blue,
                ),
                
                const SizedBox(width: 8),
                
                // Movimientos
                _buildStatCard(
                  icon: Icons.touch_app,
                  label: 'Movimientos',
                  value: moves.toString(),
                  color: Colors.orange,
                ),
                
                const SizedBox(width: 8),
                
                // Pares encontrados
                _buildStatCard(
                  icon: Icons.check_circle,
                  label: 'Pares',
                  value: '$pairsFound/$totalPairs',
                  color: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Barra de progreso
            LinearProgressIndicator(
              value: totalPairs > 0 ? pairsFound / totalPairs : 0,
              backgroundColor: Colors.grey.shade200,
              color: Colors.green,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            
            const SizedBox(height: 12),
            
            // Botón de reinicio
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onRestart,
                icon: const Icon(Icons.refresh),
                label: const Text('Reiniciar Juego'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye una tarjeta de estadística
  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
