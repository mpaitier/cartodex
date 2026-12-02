/// Filtre de partage du détail d'un set : parmi les cartes d'un compte
/// précis (voir `SetDetailState.sharingFilterAccountId`), celles qu'il
/// est le seul à posséder, ou celles qu'au moins un autre compte a
/// aussi.
///
/// Les deux valeurs autres que [all] forment une partition des cartes
/// de ce compte.
enum SharingFilter {
  /// Aucun filtre de partage (défaut).
  all,

  /// Cartes qu'aucun autre compte, principal ou secondaire, ne possède.
  unique,

  /// Cartes qu'au moins un autre compte possède aussi.
  shared,
}
