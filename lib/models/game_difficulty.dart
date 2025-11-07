/// Enumeración que define los niveles de dificultad del juego
enum GameDifficulty {
  /// Nivel fácil: 4x4 (16 cartas, 8 pares)
  easy,
  
  /// Nivel medio: 6x6 (36 cartas, 18 pares)
  medium,
}

/// Extensión para obtener propiedades de cada dificultad
extension GameDifficultyExtension on GameDifficulty {
  /// Retorna el número de cartas según la dificultad
  int get cardCount {
    switch (this) {
      case GameDifficulty.easy:
        return 16;
      case GameDifficulty.medium:
        return 36;
    }
  }

  /// Retorna el número de pares según la dificultad
  int get pairCount {
    return cardCount ~/ 2;
  }

  /// Retorna el número de columnas del grid
  int get gridColumns {
    switch (this) {
      case GameDifficulty.easy:
        return 4;
      case GameDifficulty.medium:
        return 6;
    }
  }

  /// Retorna los puntos base según la dificultad
  int get basePoints {
    switch (this) {
      case GameDifficulty.easy:
        return 1000;
      case GameDifficulty.medium:
        return 2000;
    }
  }

  /// Retorna el nombre legible de la dificultad
  String get displayName {
    switch (this) {
      case GameDifficulty.easy:
        return 'Fácil (4x4)';
      case GameDifficulty.medium:
        return 'Medio (6x6)';
    }
  }
}
