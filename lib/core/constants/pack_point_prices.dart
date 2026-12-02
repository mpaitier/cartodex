import 'card_rarities.dart';

/// Barème de la boutique de points de booster de TCG Pocket.
///
/// Chaque booster ouvert rapporte [pointsPerBooster] points, cumulés
/// par extension. Ces points s'échangent contre une carte précise de
/// l'extension, à un prix qui ne dépend que de sa rareté.
///
/// Les prix sont saisis à la main d'après le jeu : à mettre à jour ici
/// si le jeu les change. Les cartes promo ne sont pas vendues dans la
/// boutique (voir `CardSet.isPromo`), et une carte sans rareté connue
/// n'a pas de prix.
abstract class PackPointPrices {
  /// Points gagnés à chaque ouverture de booster.
  static const int pointsPerBooster = 5;

  static const Map<CardRarity, int> _byRarity = {
    CardRarity(RarityGroup.diamond, 1): 35,
    CardRarity(RarityGroup.diamond, 2): 70,
    CardRarity(RarityGroup.diamond, 3): 150,
    CardRarity(RarityGroup.diamond, 4): 500,
    CardRarity(RarityGroup.star, 1): 400,
    CardRarity(RarityGroup.star, 2): 1250,
    CardRarity(RarityGroup.star, 3): 1500,
    CardRarity(RarityGroup.crown, 1): 2500,
    CardRarity(RarityGroup.shiny, 1): 1000,
    CardRarity(RarityGroup.shiny, 2): 1350,
  };

  /// Prix en points d'une carte de rareté brute [rarityCode]
  /// (`PokemonCard.rarity`), ou `null` si la rareté est absente ou
  /// inconnue.
  static int? priceOf(String? rarityCode) {
    final rarity = CardRarity.fromCode(rarityCode);
    return rarity == null ? null : _byRarity[rarity];
  }
}
