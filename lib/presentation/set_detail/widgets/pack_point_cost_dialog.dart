import 'package:flutter/material.dart';

import '../../../domain/entities/pack_point_cost.dart';
import '../../../l10n/l10n.dart';
import 'pack_point_cost_line_row.dart';
import 'pack_point_cost_total_row.dart';

/// Détail du coût en points de booster, ouvert par un tap sur
/// `PackPointCostBanner` : pour chaque rareté, le nombre de cartes à
/// acheter, leur prix unitaire et le sous-total
/// ([PackPointCostLineRow]), puis le total ([PackPointCostTotalRow]).
///
/// Porte sur les mêmes cartes que le bandeau (volet affiché et
/// filtres de contenu) : quand un filtre est actif ([isFiltered]), une
/// phrase le rappelle sous le titre.
class PackPointCostDialog extends StatelessWidget {
  const PackPointCostDialog({
    required this.cost,
    this.isFiltered = false,
    super.key,
  });

  final PackPointCost cost;
  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.packPointCostDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isFiltered) ...[
              Text(
                l10n.packPointCostDialogFiltered,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
            ],
            for (final line in cost.lines) PackPointCostLineRow(line: line),
            const Divider(height: 24),
            PackPointCostTotalRow(cost: cost),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}
