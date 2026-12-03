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

  /// Prix en points d'une carte de rareté brute [rarityCode]
  /// (`PokemonCard.rarity`), ou `null` si la rareté est absente ou
  /// inconnue.
  static int? priceOf(String? rarityCode) {
    final rarity = CardRarity.fromCode(rarityCode);
    return rarity == null ? null : priceOfRarity(rarity);
  }

  /// Prix en points d'une carte de rareté [rarity], ou `null` pour un
  /// palier absent du barème.
  static int? priceOfRarity(CardRarity rarity) {
    // Un switch plutôt qu'une Map constante : `CardRarity` hérite
    // d'Equatable, qui redéfinit `==` et `hashCode`, ce que Dart
    // interdit pour les clés d'une Map `const`.
    return switch ((rarity.group, rarity.tier)) {
      (RarityGroup.diamond, 1) => 35,
      (RarityGroup.diamond, 2) => 70,
      (RarityGroup.diamond, 3) => 150,
      (RarityGroup.diamond, 4) => 500,
      (RarityGroup.star, 1) => 400,
      (RarityGroup.star, 2) => 1250,
      (RarityGroup.star, 3) => 1500,
      (RarityGroup.crown, 1) => 2500,
      (RarityGroup.shiny, 1) => 1000,
      (RarityGroup.shiny, 2) => 1350,
      _ => null,
    };
  }
}
