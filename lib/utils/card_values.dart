/// Valores de emojis para las cartas del juego

/// Valores para nivel fácil (4x4 - 8 pares)
const List<String> easyCardValues = [
  '🎮', // Videojuego
  '🎯', // Diana
  '🎨', // Paleta
  '🎭', // Teatro
  '🎪', // Circo
  '🎸', // Guitarra
  '⚽', // Fútbol
  '🏀', // Baloncesto
];

/// Valores para nivel medio (6x6 - 18 pares)
const List<String> mediumCardValues = [
  '🎮', // Videojuego
  '🎯', // Diana
  '🎨', // Paleta
  '🎭', // Teatro
  '🎪', // Circo
  '🎸', // Guitarra
  '⚽', // Fútbol
  '🏀', // Baloncesto
  '🎾', // Tenis
  '🏈', // Fútbol americano
  '🎲', // Dados
  '🎰', // Máquina tragamonedas
  '🎳', // Bolos
  '🧩', // Puzzle
  '🚀', // Cohete
  '✨', // Estrellas
  '🎹', // Piano
  '🎺', // Trompeta
];

/// Retorna los valores según la cantidad de pares requeridos
List<String> getCardValues(int pairCount) {
  if (pairCount <= 8) {
    return easyCardValues.take(pairCount).toList();
  } else {
    return mediumCardValues.take(pairCount).toList();
  }
}
