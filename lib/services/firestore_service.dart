import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/game_difficulty.dart';

/// Modelo para las puntuaciones guardadas
class ScoreModel {
  final String id;
  final String userId;
  final String userName;
  final String difficulty;
  final int score;
  final int moves;
  final int time;
  final DateTime timestamp;

  ScoreModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.difficulty,
    required this.score,
    required this.moves,
    required this.time,
    required this.timestamp,
  });

  factory ScoreModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ScoreModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Jugador',
      difficulty: data['difficulty'] ?? 'easy',
      score: data['score'] ?? 0,
      moves: data['moves'] ?? 0,
      time: data['time'] ?? 0,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'difficulty': difficulty,
      'score': score,
      'moves': moves,
      'time': time,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}

/// Servicio para interactuar con Firestore
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Guardar una nueva puntuación
  Future<void> saveScore({
    required String userId,
    required String userName,
    required GameDifficulty difficulty,
    required int score,
    required int moves,
    required int time,
  }) async {
    try {
      final scoreData = ScoreModel(
        id: '',
        userId: userId,
        userName: userName,
        difficulty: difficulty.name,
        score: score,
        moves: moves,
        time: time,
        timestamp: DateTime.now(),
      );

      await _firestore.collection('scores').add(scoreData.toMap());
    } catch (e) {
      throw Exception('Error al guardar puntuación: $e');
    }
  }

  /// Obtener las mejores puntuaciones del usuario
  Future<List<ScoreModel>> getUserBestScores(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('scores')
          .where('userId', isEqualTo: userId)
          .orderBy('score', descending: true)
          .limit(10)
          .get();

      return snapshot.docs.map((doc) => ScoreModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Error al obtener puntuaciones: $e');
    }
  }

  /// Obtener la mejor puntuación del usuario por dificultad
  Future<int> getUserBestScoreByDifficulty(
    String userId,
    GameDifficulty difficulty,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('scores')
          .where('userId', isEqualTo: userId)
          .where('difficulty', isEqualTo: difficulty.name)
          .orderBy('score', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return 0;
      
      return ScoreModel.fromFirestore(snapshot.docs.first).score;
    } catch (e) {
      return 0;
    }
  }

  /// Obtener el leaderboard global (top 100)
  Stream<List<ScoreModel>> getGlobalLeaderboard({
    GameDifficulty? difficulty,
    int limit = 100,
  }) {
    Query query = _firestore.collection('scores');

    if (difficulty != null) {
      query = query.where('difficulty', isEqualTo: difficulty.name);
    }

    return query
        .orderBy('score', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ScoreModel.fromFirestore(doc))
            .toList());
  }

  /// Obtener el ranking del usuario (su posición global)
  Future<int> getUserRank(String userId, GameDifficulty difficulty) async {
    try {
      // Obtener la mejor puntuación del usuario
      final userBestScore = await getUserBestScoreByDifficulty(userId, difficulty);
      
      if (userBestScore == 0) return 0;

      // Contar cuántos usuarios tienen mejor puntuación
      final snapshot = await _firestore
          .collection('scores')
          .where('difficulty', isEqualTo: difficulty.name)
          .where('score', isGreaterThan: userBestScore)
          .get();

      return snapshot.docs.length + 1;
    } catch (e) {
      return 0;
    }
  }

  /// Obtener historial de partidas del usuario
  Stream<List<ScoreModel>> getUserGameHistory(String userId, {int limit = 20}) {
    return _firestore
        .collection('scores')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ScoreModel.fromFirestore(doc))
            .toList());
  }

  /// Obtener estadísticas globales
  Future<Map<String, dynamic>> getGlobalStats() async {
    try {
      final snapshot = await _firestore.collection('scores').get();
      
      if (snapshot.docs.isEmpty) {
        return {
          'totalGames': 0,
          'totalPlayers': 0,
          'averageScore': 0,
        };
      }

      final scores = snapshot.docs
          .map((doc) => ScoreModel.fromFirestore(doc))
          .toList();

      final totalGames = scores.length;
      final uniquePlayers = scores.map((s) => s.userId).toSet().length;
      final averageScore = scores.fold<int>(0, (total, s) => total + s.score) ~/ totalGames;

      return {
        'totalGames': totalGames,
        'totalPlayers': uniquePlayers,
        'averageScore': averageScore,
      };
    } catch (e) {
      return {
        'totalGames': 0,
        'totalPlayers': 0,
        'averageScore': 0,
      };
    }
  }

  /// Eliminar todas las puntuaciones del usuario (para testing)
  Future<void> deleteUserScores(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('scores')
          .where('userId', isEqualTo: userId)
          .get();

      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      throw Exception('Error al eliminar puntuaciones: $e');
    }
  }
}
