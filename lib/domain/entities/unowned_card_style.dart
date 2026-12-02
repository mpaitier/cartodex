/// Rendu d'une carte que personne ne possède dans la grille d'un set.
///
/// Entité du domaine, comme `AppLanguage` : le choix est mémorisé
/// d'un lancement à l'autre (voir `UserPreferencesRepository`) et
/// regroupé avec celui des cartes « secondaire seulement » dans
/// `CardDisplayStyle`. Les libellés affichés restent dans la
/// présentation (`UnownedCardStyleLabel`).
enum UnownedCardStyle {
  /// Illustration entièrement grisée (comportement par défaut).
  grayscale,

  /// Pas d'illustration : le numéro de la carte en grand, comme quand
  /// l'image ne charge pas. L'image n'est alors pas téléchargée.
  number,
}
