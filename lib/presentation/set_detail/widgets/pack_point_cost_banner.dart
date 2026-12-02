import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/pack_point_cost.dart';
import '../../../l10n/l10n.dart';
import 'pack_point_number_format.dart';

/// Bandeau affiché sous la barre du haut du détail d'un set : ce que
/// coûteraient les cartes manquantes du volet affiché dans la
/// boutique de points de booster, et le nombre de boosters à ouvrir
/// pour gagner ces points (ex: "12 450 pts pour compléter · ≈ 2 490
/// boosters").
///
/// Le coût est en rouge pâle ([AppColors.missingCards]), comme tout
/// ce qui concerne les cartes manquantes. Quand un filtre de booster,
/// de rareté ou de type est actif ([isFiltered]), une icône de filtre
/// le rappelle, comme dans `SetProgressSummary`.
///
/// Un tap sur le bandeau appelle [onTap] (l'écran ouvre le détail par
/// rareté, `PackPointCostDialog`). Un tap sur l'icône (i), à droite,
/// affiche seulement une bulle qui explique le calcul.
///
/// N'affiche rien quand il ne manque plus aucune carte achetable.
class PackPointCostBanner extends StatelessWidget {
  const PackPointCostBanner({
    required this.cost,
    required this.onTap,
    this.isFiltered = false,
    super.key,
  });

  final PackPointCost cost;
  final VoidCallback onTap;
  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    if (cost.isZero) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final format = packPointNumberFormat(context);
    final mutedColor = theme.colorScheme.onSurfaceVariant;
    final pointsText = l10n.packPointCostPoints(format.format(cost.points));
    final boostersText = l10n.packPointCostBoosters(
      cost.boosterCount,
      format.format(cost.boosterCount),
    );

    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(left: 16, top: 2, bottom: 2),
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
              _InfoButton(color: mutedColor),
            ],
          ),
        ),
      ),
    );
  }
}

/// L'icône (i) du bandeau : un tap affiche l'explication du calcul
/// dans une bulle, sans ouvrir le détail. La zone de tap est agrandie
/// (padding) pour rester facile à viser malgré la petite icône.
class _InfoButton extends StatelessWidget {
  const _InfoButton({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.l10n.packPointCostTooltip,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 5),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Icon(Icons.info_outline, size: 16, color: color),
      ),
    );
  }
}
