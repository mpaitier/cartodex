import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';

/// Bandeau affiché en haut du détail d'un set quand celui-ci est
/// restreint aux cartes d'un compte secondaire (voir
/// `SetDetailState.ownerFilterAccountId`) : rappelle pourquoi seules
/// certaines cartes sont visibles. Même flèche jaune que le badge de
/// possession des comptes secondaires.
///
/// Le texte suit la portée choisie dans le panneau de filtres :
/// seulement les cartes absentes du compte principal ([extrasOnly],
/// le défaut), ou toutes les cartes du compte.
class OwnerFilterBanner extends StatelessWidget {
  const OwnerFilterBanner({
    required this.accountName,
    required this.extrasOnly,
    super.key,
  });

  final String accountName;
  final bool extrasOnly;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.ownedBySecondaryAccount.withValues(alpha: 0.25),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.arrow_upward, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              extrasOnly
                  ? context.l10n.ownerExtrasFilterBanner(accountName)
                  : context.l10n.ownerFilterBanner(accountName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}