import 'package:cartodex/domain/entities/card_category.dart';
import 'package:cartodex/domain/entities/pack_point_cost.dart';
import 'package:cartodex/domain/entities/pokemon_card.dart';
import 'package:cartodex/domain/services/pack_point_cost_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

PokemonCard _card(String id, String? rarity) => PokemonCard(
      id: id,
      localId: id,
      name: id,
      category: CardCategory.pokemon,
      setId: 'A1',
      setName: 'A1',
      rarity: rarity,
    );

void main() {
  const calculator = PackPointCostCalculator();

  group('PackPointCostCalculator.compute', () {
    test('sans carte, le coût est nul', () {
      expect(calculator.compute(const []), PackPointCost.zero);
    });

    test('applique le barème de chaque rareté', () {
      final cost = calculator.compute([
        _card('c', 'C'),
        _card('u', 'U'),
        _card('r', 'R'),
        _card('rr', 'RR'),
        _card('ar', 'AR'),
        _card('sr', 'SR'),
        _card('sar', 'SAR'),
        _card('im', 'IM'),
        _card('ur', 'UR'),
        _card('s', 'S'),
        _card('ssr', 'SSR'),
      ]);
      // 35 + 70 + 150 + 500 + 400 + 1250 + 1250 + 1500 + 2500 + 1000 + 1350
      expect(cost.points, 10005);
      expect(cost.cardCount, 11);
    });

    test('ignore les cartes sans rareté connue', () {
      final cost = calculator.compute([
        _card('c', 'C'),
        _card('promo', null),
        _card('inconnue', 'XYZ'),
      ]);
      expect(cost, const PackPointCost(points: 35, cardCount: 1));
    });
  });

  group('PackPointCost.boosterCount', () {
    test('5 points par booster, arrondi au supérieur', () {
      expect(const PackPointCost(points: 35, cardCount: 1).boosterCount, 7);
      expect(const PackPointCost(points: 36, cardCount: 1).boosterCount, 8);
      expect(PackPointCost.zero.boosterCount, 0);
    });
  });
}
