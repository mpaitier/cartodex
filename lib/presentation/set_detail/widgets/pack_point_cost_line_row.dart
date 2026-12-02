import 'package:flutter/material.dart';

import '../../../core/widgets/card_rarity_icon.dart';
import '../../../domain/entities/pack_point_cost_line.dart';
import '../../../l10n/l10n.dart';
import 'pack_point_number_format.dart';

/// Une ligne de `PackPointCostDialog` : la rareté avec ses images
/// officielles, puis le calcul (ex: "◆◆   70 pts × 4 =   280 pts"),
/// le sous-total en gras et aligné à droite.
class PackPointCostLineRow extends StatelessWidget {
  const PackPointCostLineRow({required this.line, super.key});

  /// Largeur réservée à la rareté, assez grande pour quatre losanges :
  /// les calculs restent alignés d'une ligne à l'autre.
  static const double _rarityWidth = 72;

  final PackPointCostLine line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final format = packPointNumberFormat(context);
    final style = theme.textTheme.bodyMedium;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: _rarityWidth,
            child: Align(
              alignment: Alignment.centerLeft,
              child: CardRarityIcon(rarity: line.rarity, size: 14),
            ),
          ),
          Expanded(
            child: Text(
              l10n.packPointCostLine(
                format.format(line.unitPrice),
                format.format(line.count),
              ),
              style: style?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            l10n.packPointCostAmount(format.format(line.subtotal)),
            style: style?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
