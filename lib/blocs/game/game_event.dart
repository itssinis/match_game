import 'package:equatable/equatable.dart';
import '../../models/game_difficulty.dart';

/// Clase base abstracta para todos los eventos del juego
abstract class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

/// Evento para iniciar un nuevo juego con una dificultad específica
class StartNewGameEvent extends GameEvent {
  final GameDifficulty difficulty;

  const StartNewGameEvent(this.difficulty);

  @override
  List<Object?> get props => [difficulty];

  @override
  String toString() => 'StartNewGameEvent(difficulty: $difficulty)';
}

/// Evento para voltear una carta específica
class FlipCardEvent extends GameEvent {
  final int cardIndex;

  const FlipCardEvent(this.cardIndex);

  @override
  List<Object?> get props => [cardIndex];

  @override
  String toString() => 'FlipCardEvent(cardIndex: $cardIndex)';
}

/// Evento para verificar si dos cartas volteadas coinciden
class CheckMatchEvent extends GameEvent {
  const CheckMatchEvent();

  @override
  String toString() => 'CheckMatchEvent()';
}

/// Evento para voltear de nuevo las cartas que no coinciden
class ResetFlippedCardsEvent extends GameEvent {
  const ResetFlippedCardsEvent();

  @override
  String toString() => 'ResetFlippedCardsEvent()';
}

/// Evento para actualizar el temporizador del juego
class UpdateTimerEvent extends GameEvent {
  const UpdateTimerEvent();

  @override
  String toString() => 'UpdateTimerEvent()';
}

/// Evento para reiniciar el juego actual con la misma dificultad
class RestartGameEvent extends GameEvent {
  const RestartGameEvent();

  @override
  String toString() => 'RestartGameEvent()';
}

/// Evento para cambiar el nivel de dificultad
class ChangeDifficultyEvent extends GameEvent {
  final GameDifficulty difficulty;

  const ChangeDifficultyEvent(this.difficulty);

  @override
  List<Object?> get props => [difficulty];

  @override
  String toString() => 'ChangeDifficultyEvent(difficulty: $difficulty)';
}

/// Evento para pausar el juego
class PauseGameEvent extends GameEvent {
  const PauseGameEvent();

  @override
  String toString() => 'PauseGameEvent()';
}

/// Evento para reanudar el juego
class ResumeGameEvent extends GameEvent {
  const ResumeGameEvent();

  @override
  String toString() => 'ResumeGameEvent()';
}
