import 'package:flutter/material.dart';

import '../../../core/constants/card_rarities.dart';
import '../../../core/widgets/card_rarity_icon.dart';
import '../../../domain/entities/pokemon_card.dart';

/// Numéro de la carte sur 3 chiffres (ex: "#007") avec sa rareté
/// en dessous, alignés à droite. Affiché à droite de l'en-tête du
/// détail d'une carte ([CardDetailHeader][card_detail_header.dart]).
///
/// Même mise en forme que la tuile de la grille (`CardGridItem`). Une
/// carte sans rareté connue (certaines promos) n'affiche que son
/// numéro.
class CardNumberRarity extends StatelessWidget {
  const CardNumberRarity({required this.card, super.key});

  final PokemonCard card;

  @override
  Widget build(BuildContext context) {
    final rarity = CardRarity.fromCode(card.rarity);
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '#${card.localId.padLeft(3, '0')}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        if (rarity != null) ...[
          const SizedBox(height: 2),
          CardRarityIcon(rarity: rarity, size: 12),
        ],
      ],
    );
  }
}
