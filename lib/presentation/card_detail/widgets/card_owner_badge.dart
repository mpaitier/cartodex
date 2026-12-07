import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Pastille de possession d'un compte, dans la liste des comptes du
/// détail d'une carte ([CardOwnerTile][card_owner_tile.dart]).
///
/// Reprend les couleurs du badge de la grille : violet profond avec
/// une coche pour le compte principal, jaune avec une flèche montante
/// pour un compte secondaire. Un compte qui n'a pas la carte reçoit
/// une pastille grise : le rouge pâle reste réservé aux cartes que
/// personne ne possède (voir [AppColors.missingCards]).
class CardOwnerBadge extends StatelessWidget {
  const CardOwnerBadge({
    required this.isPrimary,
    required this.ownsCard,
    super.key,
  });

  static const double _radius = 14;
  static const double _iconSize = 16;

  final bool isPrimary;
  final bool ownsCard;

  @override
  Widget build(BuildContext context) {
    if (!ownsCard) {
      return CircleAvatar(
        radius: _radius,
        backgroundColor: Theme.of(context).disabledColor,
        child: const Icon(Icons.remove, size: _iconSize, color: Colors.white),
      );
    }
    if (isPrimary) {
      return const CircleAvatar(
        radius: _radius,
        backgroundColor: AppColors.ownedByPrimaryAccount,
        child: Icon(Icons.check, size: _iconSize, color: Colors.white),
      );
    }
    return const CircleAvatar(
      radius: _radius,
      backgroundColor: AppColors.ownedBySecondaryAccount,
      child: Icon(
        Icons.arrow_upward,
        size: _iconSize,
        color: AppColors.onOwnedBySecondaryAccount,
      ),
    );
  }
}
