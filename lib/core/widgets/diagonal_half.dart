/// Une des deux moitiés d'un widget coupé par la diagonale qui va du
/// coin haut gauche au coin bas droit (voir `DiagonalGrayscaleSplit`).
enum DiagonalHalf {
  /// Le triangle du dessus : coins haut gauche, haut droit, bas droit.
  upper,

  /// Le triangle du dessous : coins haut gauche, bas gauche, bas droit.
  lower,
}
