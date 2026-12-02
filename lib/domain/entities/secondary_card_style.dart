/// Rendu d'une carte possédée par au moins un compte secondaire, mais
/// pas par le compte principal, dans la grille d'un set.
///
/// Les deux premières valeurs coupent l'illustration en deux par la
/// diagonale haut gauche - bas droit : une moitié en couleur, l'autre
/// grisée. La troisième grise toute l'illustration, ce qui n'a de sens
/// que si les cartes non possédées ne sont pas déjà grisées elles
/// aussi (voir `CardDisplayStyle.allows`).
///
/// Les libellés affichés restent dans la présentation
/// (`SecondaryCardStyleLabel`).
enum SecondaryCardStyle {
  /// Moitié basse en couleur, moitié haute grisée (comportement par
  /// défaut, celui de l'app avant l'arrivée du réglage).
  bottomColored,

  /// Moitié haute en couleur, moitié basse grisée.
  topColored,

  /// Illustration entièrement grisée. Réservé au cas où les cartes non
  /// possédées affichent leur numéro (`UnownedCardStyle.number`).
  grayscale,
}
