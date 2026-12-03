import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/pack_point_cost.dart';
import '../../../l10n/l10n.dart';
import 'pack_point_number_format.dart';

/// Dernière ligne de `PackPointCostDialog` : le total en points, en
/// rouge pâle comme dans le bandeau, et en dessous le nombre de
/// boosters à ouvrir pour les gagner.
class PackPointCostTotalRow extends StatelessWidget {
  const PackPointCostTotalRow({required this.cost, super.key});

  final PackPointCost cost;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final format = packPointNumberFormat(context);
    final style = theme.textTheme.titleSmall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.packPointCostTotal, style: style)),
            Text(
              l10n.packPointCostAmount(format.format(cost.points)),
              style: style?.copyWith(
                color: AppColors.missingCards,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          l10n.packPointCostBoosters(
            cost.boosterCount,
            format.format(cost.boosterCount),
          ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
