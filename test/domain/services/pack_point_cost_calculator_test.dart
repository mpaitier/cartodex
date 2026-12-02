import 'package:cartodex/core/constants/card_rarities.dart';
import 'package:cartodex/domain/entities/card_category.dart';
import 'package:cartodex/domain/entities/pack_point_cost.dart';
import 'package:cartodex/domain/entities/pack_point_cost_line.dart';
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

PackPointCostLine _line(
  RarityGroup group,
  int tier,
  int unitPrice,
  int count,
) =>
    PackPointCostLine(
      rarity: CardRarity(group, tier),
      unitPrice: unitPrice,
      count: count,
    );

void main() {
  const calculator = PackPointCostCalculator();

  group('PackPointCostCalculator.compute', () {
    test('sans carte, le coût est nul', () {
      final cost = calculator.compute(const []);
      expect(cost, PackPointCost.zero);
      expect(cost.isZero, isTrue);
      expect(cost.points, 0);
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
      // 35 + 70 + 150 + 500 + 400 + 1250 × 2 + 1500 + 2500 + 1000 + 1350
      expect(cost.points, 10005);
      expect(cost.cardCount, 11);
    });

    test('une ligne par rareté, de la plus commune à la plus rare', () {
      final cost = calculator.compute([
        _card('ur', 'UR'),
        _card('u1', 'U'),
        _card('sr', 'SR'),
        _card('u2', 'U'),
        _card('sar', 'SAR'),
      ]);
      expect(cost.lines, [
        _line(RarityGroup.diamond, 2, 70, 2),
        _line(RarityGroup.star, 2, 1250, 2),
        _line(RarityGroup.crown, 1, 2500, 1),
      ]);
      expect(cost.lines.first.subtotal, 140);
    });

    test('ignore les cartes sans rareté connue', () {
      final cost = calculator.compute([
        _card('c', 'C'),
        _card('promo', null),
        _card('inconnue', 'XYZ'),
      ]);
      expect(cost.lines, [_line(RarityGroup.diamond, 1, 35, 1)]);
    });
  });

  group('PackPointCost.boosterCount', () {
    test('5 points par booster, arrondi au supérieur', () {
      expect(
        PackPointCost(lines: [_line(RarityGroup.diamond, 1, 35, 1)])
            .boosterCount,
        7,
      );
      expect(
        PackPointCost(lines: [_line(RarityGroup.diamond, 1, 36, 1)])
            .boosterCount,
        8,
      );
      expect(PackPointCost.zero.boosterCount, 0);
    });
  });
}
