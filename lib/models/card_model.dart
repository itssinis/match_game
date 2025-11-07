import 'package:equatable/equatable.dart';

/// Modelo que representa una carta individual en el juego de memoria
class CardModel extends Equatable {
  /// Identificador único de la carta
  final String id;

  /// Valor/contenido de la carta (emoji)
  final String value;

  /// Indica si la carta está volteada (visible)
  final bool isFlipped;

  /// Indica si la carta ya encontró su par
  final bool isMatched;

  /// Posición de la carta en el grid
  final int index;

  const CardModel({
    required this.id,
    required this.value,
    this.isFlipped = false,
    this.isMatched = false,
    required this.index,
  });

  /// Crea una copia de la carta con los campos modificados
  CardModel copyWith({
    String? id,
    String? value,
    bool? isFlipped,
    bool? isMatched,
    int? index,
  }) {
    return CardModel(
      id: id ?? this.id,
      value: value ?? this.value,
      isFlipped: isFlipped ?? this.isFlipped,
      isMatched: isMatched ?? this.isMatched,
      index: index ?? this.index,
    );
  }

  @override
  List<Object?> get props => [id, value, isFlipped, isMatched, index];

  @override
  String toString() {
    return 'CardModel(id: $id, value: $value, isFlipped: $isFlipped, isMatched: $isMatched, index: $index)';
  }
}
