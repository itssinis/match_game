import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/game_service.dart';

/// Widget que muestra las estadísticas guardadas en Local Storage
class StatsDialog extends StatelessWidget {
  const StatsDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400),
        child: FutureBuilder<Map<String, dynamic>>(
          future: _loadStats(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError) {
              return const SizedBox(
                height: 200,
                child: Center(child: Text('Error al cargar estadísticas')),
              );
            }

            final stats = snapshot.data!;
            final gameService = GameService();

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '📊 Estadísticas',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Mejores Puntuaciones (LOCAL STORAGE)
                  const Text(
                    '🏆 Mejores Puntuaciones',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  _buildScoreCard(
                    difficulty: 'Fácil (4x4)',
                    score: stats['bestScores']['easy'],
                    icon: Icons.sentiment_satisfied,
                    color: Colors.green,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  _buildScoreCard(
                    difficulty: 'Medio (6x6)',
                    score: stats['bestScores']['medium'],
                    icon: Icons.sentiment_neutral,
                    color: Colors.orange,
                  ),
                  
                  const Divider(height: 32),
                  
                  // Estadísticas Globales (LOCAL STORAGE)
                  const Text(
                    '📈 Estadísticas Globales',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  _buildStatRow(
                    icon: Icons.videogame_asset,
                    label: 'Partidas Jugadas',
                    value: stats['globalStats']['gamesPlayed'].toString(),
                    color: Colors.blue,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  _buildStatRow(
                    icon: Icons.touch_app,
                    label: 'Movimientos Totales',
                    value: stats['globalStats']['totalMoves'].toString(),
                    color: Colors.orange,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  _buildStatRow(
                    icon: Icons.timer,
                    label: 'Tiempo Total Jugado',
                    value: gameService.formatTime(stats['globalStats']['totalTime']),
                    color: Colors.green,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Botón para limpiar estadísticas
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showClearConfirmation(context),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Limpiar Estadísticas'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Nota sobre storage
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Estas estadísticas se guardan en Local Storage y persisten entre sesiones.',
                            style: TextStyle(fontSize: 12, color: Colors.blue),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> _loadStats() async {
    final storage = await StorageService.getInstance();
    final bestScores = await storage.getAllBestScores();
    final globalStats = await storage.getGlobalStats();

    return {
      'bestScores': bestScores,
      'globalStats': globalStats,
    };
  }

  Widget _buildScoreCard({
    required String difficulty,
    required int score,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              difficulty,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
          Text(
            score > 0 ? score.toString() : '-',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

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
            style: const TextStyle(fontSize: 14),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  void _showClearConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Limpiar Estadísticas'),
        content: const Text(
          '¿Estás seguro de que quieres borrar todas las estadísticas guardadas? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final storage = await StorageService.getInstance();
              await storage.clearAllStats();
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Estadísticas eliminadas correctamente'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
