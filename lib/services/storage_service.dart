import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/game_difficulty.dart';

/// Servicio que maneja el almacenamiento local y de sesión
/// 
/// LOCAL STORAGE (shared_preferences):
/// - Persiste datos incluso después de cerrar el navegador
/// - Usado para: mejores puntuaciones, preferencias de usuario
/// 
/// SESSION STORAGE (memoria + shared_preferences temporal):
/// - Datos se pierden al cerrar la pestaña/navegador
/// - Usado para: partida actual en progreso
class StorageService {
  static const String _bestScorePrefix = 'best_score_';
  static const String _gamesPlayedKey = 'games_played';
  static const String _totalMovesKey = 'total_moves';
  static const String _totalTimeKey = 'total_time';
  static const String _lastDifficultyKey = 'last_difficulty';
  
  // Session Storage (en memoria)
  static const String _sessionGameStateKey = 'session_game_state';
  static const String _sessionStartTimeKey = 'session_start_time';

  // Singleton
  static StorageService? _instance;
  SharedPreferences? _prefs;

  StorageService._();

  static Future<StorageService> getInstance() async {
    _instance ??= StorageService._();
    _instance!._prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  // ============================================
  // LOCAL STORAGE - Persistencia permanente
  // ============================================

  /// Guarda la mejor puntuación para una dificultad específica
  Future<void> saveBestScore(GameDifficulty difficulty, int score) async {
    final key = '$_bestScorePrefix${difficulty.name}';
    final currentBest = await getBestScore(difficulty);
    
    if (score > currentBest) {
      await _prefs?.setInt(key, score);
    }
  }

  /// Obtiene la mejor puntuación para una dificultad específica
  Future<int> getBestScore(GameDifficulty difficulty) async {
    final key = '$_bestScorePrefix${difficulty.name}';
    return _prefs?.getInt(key) ?? 0;
  }

  /// Guarda estadísticas globales del jugador
  Future<void> saveGameStats({
    required int moves,
    required int time,
  }) async {
    // Incrementar juegos jugados
    final gamesPlayed = (_prefs?.getInt(_gamesPlayedKey) ?? 0) + 1;
    await _prefs?.setInt(_gamesPlayedKey, gamesPlayed);

    // Acumular movimientos totales
    final totalMoves = (_prefs?.getInt(_totalMovesKey) ?? 0) + moves;
    await _prefs?.setInt(_totalMovesKey, totalMoves);

    // Acumular tiempo total
    final totalTime = (_prefs?.getInt(_totalTimeKey) ?? 0) + time;
    await _prefs?.setInt(_totalTimeKey, totalTime);
  }

  /// Obtiene las estadísticas globales del jugador
  Future<Map<String, int>> getGlobalStats() async {
    return {
      'gamesPlayed': _prefs?.getInt(_gamesPlayedKey) ?? 0,
      'totalMoves': _prefs?.getInt(_totalMovesKey) ?? 0,
      'totalTime': _prefs?.getInt(_totalTimeKey) ?? 0,
    };
  }

  /// Guarda la última dificultad seleccionada
  Future<void> saveLastDifficulty(GameDifficulty difficulty) async {
    await _prefs?.setString(_lastDifficultyKey, difficulty.name);
  }

  /// Obtiene la última dificultad seleccionada
  Future<GameDifficulty> getLastDifficulty() async {
    final difficultyName = _prefs?.getString(_lastDifficultyKey);
    
    if (difficultyName == 'medium') {
      return GameDifficulty.medium;
    }
    return GameDifficulty.easy;
  }

  /// Limpia todas las estadísticas permanentes
  Future<void> clearAllStats() async {
    await _prefs?.clear();
  }

  // ============================================
  // SESSION STORAGE - Datos temporales
  // ============================================

  /// Guarda el estado actual del juego en sesión (se pierde al cerrar)
  Future<void> saveSessionGameState({
    required List<String> cardIds,
    required List<bool> flippedStates,
    required List<bool> matchedStates,
    required int moves,
    required int pairsFound,
    required int timeElapsed,
    required String difficulty,
  }) async {
    final gameState = {
      'cardIds': cardIds,
      'flippedStates': flippedStates,
      'matchedStates': matchedStates,
      'moves': moves,
      'pairsFound': pairsFound,
      'timeElapsed': timeElapsed,
      'difficulty': difficulty,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    // En web, esto actúa como sessionStorage
    // Los datos se pierden al cerrar la pestaña
    await _prefs?.setString(_sessionGameStateKey, jsonEncode(gameState));
  }

  /// Recupera el estado del juego desde la sesión
  Future<Map<String, dynamic>?> getSessionGameState() async {
    final stateJson = _prefs?.getString(_sessionGameStateKey);
    
    if (stateJson == null) return null;

    try {
      final state = jsonDecode(stateJson) as Map<String, dynamic>;
      
      // Verificar que no haya expirado (por ejemplo, 1 hora)
      final timestamp = state['timestamp'] as int;
      final now = DateTime.now().millisecondsSinceEpoch;
      final oneHour = 60 * 60 * 1000;
      
      if (now - timestamp > oneHour) {
        await clearSessionGameState();
        return null;
      }
      
      return state;
    } catch (e) {
      return null;
    }
  }

  /// Limpia el estado de la sesión
  Future<void> clearSessionGameState() async {
    await _prefs?.remove(_sessionGameStateKey);
    await _prefs?.remove(_sessionStartTimeKey);
  }

  /// Guarda la hora de inicio de la sesión
  Future<void> saveSessionStartTime() async {
    await _prefs?.setInt(
      _sessionStartTimeKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Obtiene la hora de inicio de la sesión
  Future<DateTime?> getSessionStartTime() async {
    final timestamp = _prefs?.getInt(_sessionStartTimeKey);
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  // ============================================
  // Métodos de utilidad
  // ============================================

  /// Verifica si hay una sesión de juego guardada
  Future<bool> hasActiveSession() async {
    final state = await getSessionGameState();
    return state != null;
  }

  /// Obtiene todas las mejores puntuaciones
  Future<Map<String, int>> getAllBestScores() async {
    return {
      'easy': await getBestScore(GameDifficulty.easy),
      'medium': await getBestScore(GameDifficulty.medium),
    };
  }
}
