/// Cartes montrées par le détail d'un set ouvert depuis le profil d'un
/// compte secondaire (voir `SetDetailState.ownerFilterAccountId`).
enum OwnerCardsScope {
  /// Seulement les cartes que ce compte possède et que le compte
  /// principal n'a pas (défaut) : ce que le compte apporte en plus.
  extras,

  /// Toutes les cartes que ce compte possède, y compris celles que le
  /// compte principal a aussi.
  all,
}
