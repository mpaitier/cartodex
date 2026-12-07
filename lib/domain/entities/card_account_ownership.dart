import 'package:equatable/equatable.dart';

import 'account.dart';

/// Possession d'une carte précise par un compte suivi.
///
/// Renvoyée par `GetCardOwnership`, une entrée par compte, que le
/// compte ait la carte ou non : l'écran de détail d'une carte liste
/// tous les comptes et indique pour chacun s'il la possède.
class CardAccountOwnership extends Equatable {
  const CardAccountOwnership({
    required this.account,
    required this.ownsCard,
  });

  final Account account;

  /// Vrai si [account] possède la carte.
  final bool ownsCard;

  @override
  List<Object?> get props => [account, ownsCard];
}
