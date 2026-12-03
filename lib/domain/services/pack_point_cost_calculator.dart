import '../../core/constants/card_rarities.dart';
import '../../core/constants/pack_point_prices.dart';
import '../entities/pack_point_cost.dart';
import '../entities/pack_point_cost_line.dart';
import '../entities/pokemon_card.dart';

/// Additionne le prix en points de booster ([PackPointPrices]) d'un
/// ensemble de cartes, rareté par rareté.
///
/// Les cartes sans prix (rareté absente ou inconnue, comme certaines
/// promos) sont ignorées. Deux codes bruts de même palier (`SR` et
/// `SAR`) tombent sur la même ligne, comme dans le jeu.
///
/// Ne décide pas quelles cartes manquent : l'appelant passe
/// directement les cartes à acheter (voir
/// `SetDetailState.missingPackPointCostForGroup`). Fonction pure,
/// testable seule, comme `BoosterExpectedValue`.
class PackPointCostCalculator {
  const PackPointCostCalculator();

  PackPointCost compute(Iterable<PokemonCard> cards) {
    // Map non constante : `CardRarity` redéfinit `==` (Equatable), ce
    // qui est permis pour une Map ordinaire.
    final countByRarity = <CardRarity, int>{};
    for (final card in cards) {
      final rarity = CardRarity.fromCode(card.rarity);
      if (rarity == null) continue;
      if (PackPointPrices.priceOfRarity(rarity) == null) continue;
      countByRarity[rarity] = (countByRarity[rarity] ?? 0) + 1;
    }
    if (countByRarity.isEmpty) return PackPointCost.zero;

    final lines = <PackPointCostLine>[];
    for (final rarity in CardRarity.allTiers) {
      final count = countByRarity[rarity];
      final unitPrice = PackPointPrices.priceOfRarity(rarity);
      if (count == null || unitPrice == null) continue;
      lines.add(
        PackPointCostLine(rarity: rarity, unitPrice: unitPrice, count: count),
      );
    }
    return PackPointCost(lines: lines);
  }
}
