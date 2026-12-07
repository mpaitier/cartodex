import 'package:flutter/material.dart';

import '../../../domain/entities/card_set.dart';
import '../../../domain/entities/pokemon_card.dart';
import '../../card_sets/widgets/card_set_logo.dart';
import 'card_number_rarity.dart';

/// En-tête du détail d'une carte, placé dans la barre du haut juste
/// après la flèche de retour : logo du set à gauche, nom de la carte
/// au centre, numéro et rareté à droite ([CardNumberRarity]).
///
/// Le nom suit la langue de l'app, comme dans la grille (voir
/// `PokemonCard.localizedName`). Le logo réutilise [CardSetLogo], avec
/// le même repli sur une icône quand il manque ; le nom du set reste
/// lisible en tooltip et pour l'accessibilité.
class CardDetailHeader extends StatelessWidget {
  const CardDetailHeader({required this.card, required this.set, super.key});

  /// Largeur et hauteur réservées au logo du set : assez pour qu'il
  /// reste lisible sans écraser le nom de la carte.
  static const double _logoWidth = 56;
  static const double _logoHeight = 32;

  final PokemonCard card;
  final CardSet set;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return Row(
      children: [
        Tooltip(
          message: set.name,
          child: SizedBox(
            width: _logoWidth,
            height: _logoHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: CardSetLogo(url: set.logoUrl),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            card.localizedName(languageCode),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        CardNumberRarity(card: card),
      ],
    );
  }
}
