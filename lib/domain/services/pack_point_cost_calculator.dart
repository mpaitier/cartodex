import '../../core/constants/pack_point_prices.dart';
import '../entities/pack_point_cost.dart';
import '../entities/pokemon_card.dart';

/// Additionne le prix en points de booster ([PackPointPrices]) d'un
/// ensemble de cartes.
///
/// Les cartes sans prix (rareté absente ou inconnue, comme certaines
/// promos) sont ignorées : elles ne comptent ni dans les points ni
/// dans le nombre de cartes.
///
/// Ne décide pas quelles cartes manquent : l'appelant passe
/// directement les cartes à acheter (voir
/// `SetDetailState.missingPackPointCostForGroup`). Fonction pure,
/// testable seule, comme `BoosterExpectedValue`.
class PackPointCostCalculator {
  const PackPointCostCalculator();

  PackPointCost compute(Iterable<PokemonCard> cards) {
    var points = 0;
    var cardCount = 0;
    for (final card in cards) {
      final price = PackPointPrices.priceOf(card.rarity);
      if (price == null) continue;
      points += price;
      cardCount++;
    }
    if (cardCount == 0) return PackPointCost.zero;
    return PackPointCost(points: points, cardCount: cardCount);
  }
}
