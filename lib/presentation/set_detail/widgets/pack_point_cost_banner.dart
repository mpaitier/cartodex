import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/pack_point_cost.dart';
import '../../../l10n/l10n.dart';

/// Bandeau affiché sous la barre du haut du détail d'un set : ce que
/// coûteraient les cartes manquantes du volet affiché dans la
/// boutique de points de booster, et le nombre de boosters à ouvrir
/// pour gagner ces points (ex: "12 450 pts pour compléter · ≈ 2 490
/// boosters").
///
/// Le coût est en rouge pâle ([AppColors.missingCards]), comme tout
/// ce qui concerne les cartes manquantes. Quand un filtre de booster,
/// de rareté ou de type est actif ([isFiltered]), une icône de filtre
/// le rappelle, comme dans `SetProgressSummary`. Un tap affiche une
/// bulle qui explique le calcul.
///
/// N'affiche rien quand il ne manque plus aucune carte achetable.
class PackPointCostBanner extends StatelessWidget {
  const PackPointCostBanner({
    required this.cost,
    this.isFiltered = false,
    super.key,
  });

  final PackPointCost cost;
  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    if (cost.isZero) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = context.l10n;
    // Séparateur de milliers selon la langue de l'app ("12 450" en
    // français, "12,450" en anglais).
    final format = NumberFormat.decimalPattern(l10n.localeName);
    final mutedColor = theme.colorScheme.onSurfaceVariant;
    final pointsText = l10n.packPointCostPoints(format.format(cost.points));
    final boostersText = l10n.packPointCostBoosters(
      cost.boosterCount,
      format.format(cost.boosterCount),
    );

    return Tooltip(
      message: l10n.packPointCostTooltip,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 5),
      child: Container(
        width: double.infinity,
        color: theme.colorScheme.surfaceContainerHighest,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            Icon(Icons.storefront_outlined, size: 16, color: mutedColor),
            const SizedBox(width: 8),
            if (isFiltered) ...[
              Icon(Icons.filter_list, size: 16, color: mutedColor),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: pointsText,
                      style: const TextStyle(
                        color: AppColors.missingCards,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: ' · $boostersText',
                      style: TextStyle(color: mutedColor),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge,
              ),
            ),
            Icon(Icons.info_outline, size: 16, color: mutedColor),
          ],
        ),
      ),
    );
  }
}
