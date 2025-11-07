import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../blocs/game/game_bloc.dart';
import '../blocs/game/game_event.dart';
import '../blocs/game/game_state.dart';
import '../models/game_difficulty.dart';
import '../services/storage_service.dart';
import '../services/firebase_auth_service.dart';
import 'widgets/game_header.dart';
import 'widgets/game_grid.dart';
import 'game_complete_dialog.dart';
import 'stats_dialog.dart';
import 'login_view.dart';

/// Vista principal del juego de memoria
class GameView extends StatefulWidget {
  const GameView({super.key});

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> {
  StorageService? _storageService;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeStorage();
  }

  Future<void> _initializeStorage() async {
    _storageService = await StorageService.getInstance();
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _storageService == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return BlocProvider(
      create: (context) => GameBloc(storageService: _storageService!)
        ..add(const StartNewGameEvent(GameDifficulty.easy)),
      child: const _GameViewContent(),
    );
  }
}

class _GameViewContent extends StatelessWidget {
  const _GameViewContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          'Memory Match',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Botón de perfil/cerrar sesión
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle),
            tooltip: 'Perfil',
            itemBuilder: (context) {
              final user = FirebaseAuth.instance.currentUser;
              final displayName = (user != null && user.isAnonymous)
                  ? (user.displayName ?? 'Jugador Anónimo')
                  : (user?.displayName ?? 'Jugador');

              return <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  enabled: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (user != null && !user.isAnonymous)
                        Text(
                          user.email ?? '',
                          style: const TextStyle(fontSize: 12),
                        )
                      else
                        const Text(
                          'Cuenta anónima',
                          style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                        ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'logout',
                  child: const Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Cerrar Sesión'),
                    ],
                  ),
                ),
              ];
            },
            onSelected: (value) async {
              if (value == 'logout') {
                final shouldLogout = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Cerrar Sesión'),
                    content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: const Text('Cancelar'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Cerrar Sesión'),
                      ),
                    ],
                  ),
                );

                if (shouldLogout == true && context.mounted) {
                  try {
                    await FirebaseAuthService().signOut();
                  } catch (e) {
                    // Mostrar error si falla el signOut
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error al cerrar sesión: $e')),
                      );
                    }
                    return;
                  }

                  // Asegurar navegación al login (limpiando la pila)
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginView()),
                      (route) => false,
                    );
                  }
                }
              }
            },
          ),
          // Botón de estadísticas
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Ver estadísticas',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const StatsDialog(),
              );
            },
          ),
          // Selector de dificultad
          PopupMenuButton<GameDifficulty>(
            icon: const Icon(Icons.tune),
            tooltip: 'Cambiar dificultad',
            onSelected: (difficulty) {
              context.read<GameBloc>().add(ChangeDifficultyEvent(difficulty));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: GameDifficulty.easy,
                child: Row(
                  children: [
                    Icon(Icons.sentiment_satisfied, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Fácil (4x4)'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: GameDifficulty.medium,
                child: Row(
                  children: [
                    Icon(Icons.sentiment_neutral, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('Medio (6x6)'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: BlocConsumer<GameBloc, GameState>(
        listener: (context, state) {
          // Mostrar diálogo cuando se complete el juego
          if (state is GameCompletedState) {
            Future.delayed(const Duration(milliseconds: 500), () {
              if (!context.mounted) return;
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) => GameCompleteDialog(
                  totalMoves: state.totalMoves,
                  totalTime: state.totalTime,
                  score: state.score,
                  difficulty: state.difficulty,
                  onPlayAgain: () {
                    Navigator.of(dialogContext).pop();
                    context.read<GameBloc>().add(const RestartGameEvent());
                  },
                  onChangeDifficulty: () {
                    Navigator.of(dialogContext).pop();
                    _showDifficultySelector(context);
                  },
                ),
              );
            });
          }
        },
        builder: (context, state) {
          if (state is GameInitialState) {
            return _buildInitialView(context);
          } else if (state is GameLoadingState) {
            return _buildLoadingView();
          } else if (state is GamePlayingState) {
            return _buildPlayingView(context, state);
          } else if (state is GameErrorState) {
            return _buildErrorView(context, state);
          }
          
          return const SizedBox.shrink();
        },
      ),
    );
  }

  /// Vista inicial antes de comenzar el juego
  Widget _buildInitialView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          const Text(
            'Memory Match',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 48),
          ElevatedButton.icon(
            onPressed: () {
              context.read<GameBloc>().add(const StartNewGameEvent(GameDifficulty.easy));
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Iniciar Juego'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              textStyle: const TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }

  /// Vista de carga
  Widget _buildLoadingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Preparando el juego...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  /// Vista principal del juego en progreso
  Widget _buildPlayingView(BuildContext context, GamePlayingState state) {
    return Column(
      children: [
        // Encabezado con estadísticas
        GameHeader(
          moves: state.moves,
          pairsFound: state.pairsFound,
          totalPairs: state.totalPairs,
          timeElapsed: state.timeElapsed,
          onRestart: () {
            _showRestartConfirmation(context);
          },
        ),
        
        // Grid de cartas
        Expanded(
          child: SingleChildScrollView(
            child: GameGrid(
              cards: state.cards,
              difficulty: state.difficulty,
              onCardTap: (index) {
                context.read<GameBloc>().add(FlipCardEvent(index));
              },
            ),
          ),
        ),
      ],
    );
  }

  /// Vista de error
  Widget _buildErrorView(BuildContext context, GameErrorState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Error',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context.read<GameBloc>().add(const StartNewGameEvent(GameDifficulty.easy));
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Intentar de nuevo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Muestra diálogo de confirmación para reiniciar
  void _showRestartConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reiniciar Juego'),
        content: const Text('¿Estás seguro de que quieres reiniciar el juego? Se perderá tu progreso actual.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<GameBloc>().add(const RestartGameEvent());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reiniciar'),
          ),
        ],
      ),
    );
  }

  /// Muestra selector de dificultad
  void _showDifficultySelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Seleccionar Dificultad'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDifficultyOption(
              context: context,
              dialogContext: dialogContext,
              difficulty: GameDifficulty.easy,
              icon: Icons.sentiment_satisfied,
              color: Colors.green,
            ),
            const SizedBox(height: 12),
            _buildDifficultyOption(
              context: context,
              dialogContext: dialogContext,
              difficulty: GameDifficulty.medium,
              icon: Icons.sentiment_neutral,
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  /// Construye una opción de dificultad
  Widget _buildDifficultyOption({
    required BuildContext context,
    required BuildContext dialogContext,
    required GameDifficulty difficulty,
    required IconData icon,
    required Color color,
  }) {
    return InkWell(
      onTap: () {
        Navigator.of(dialogContext).pop();
        context.read<GameBloc>().add(StartNewGameEvent(difficulty));
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 16),
            Text(
              difficulty.displayName,
              style: TextStyle(
                fontSize: 18,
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
