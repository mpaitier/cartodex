import 'package:flutter/material.dart';

import '../../../domain/entities/card_account_ownership.dart';
import '../../../l10n/l10n.dart';
import 'card_owner_badge.dart';

/// Une ligne de la liste des comptes du détail d'une carte : pastille
/// de possession ([CardOwnerBadge]), nom du compte, son rôle
/// (principal ou secondaire) et, à droite, « Possédée » ou « Non
/// possédée ».
///
/// Un tap sur la ligne bascule la possession de la carte pour ce
/// compte ([onTap]). Composant purement visuel : la bascule elle-même
/// est faite par le parent.
class CardOwnerTile extends StatelessWidget {
  const CardOwnerTile({
    required this.ownership,
    required this.onTap,
    super.key,
  });

  final CardAccountOwnership ownership;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final account = ownership.account;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      leading: CardOwnerBadge(
        isPrimary: account.isPrimary,
        ownsCard: ownership.ownsCard,
      ),
      title: Text(account.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        account.isPrimary
            ? l10n.cardDetailPrimaryAccount
            : l10n.cardDetailSecondaryAccount,
      ),
      trailing: Text(
        ownership.ownsCard ? l10n.cardDetailOwned : l10n.cardDetailNotOwned,
        style: theme.textTheme.labelLarge?.copyWith(
          color: ownership.ownsCard ? null : theme.disabledColor,
        ),
      ),
    );
  }
}
