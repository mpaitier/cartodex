import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

/// Titre de la section des comptes du détail d'une carte, avec à
/// droite le nombre de comptes qui ont la carte sur le nombre total
/// (ex: « 2 sur 3 »).
///
/// Le compteur n'apparaît que lorsque [ownerCount] et [accountCount]
/// sont fournis : pendant le chargement, en cas d'échec ou sans aucun
/// compte, seul le titre reste.
class CardOwnersHeader extends StatelessWidget {
  const CardOwnersHeader({this.ownerCount, this.accountCount, super.key});

  final int? ownerCount;
  final int? accountCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final owned = ownerCount;
    final total = accountCount;
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.cardDetailOwnersTitle,
            style: theme.textTheme.titleMedium,
          ),
        ),
        if (owned != null && total != null)
          Text(
            l10n.cardDetailOwnersCount(owned, total),
            style: theme.textTheme.labelLarge,
          ),
      ],
    );
  }
}
