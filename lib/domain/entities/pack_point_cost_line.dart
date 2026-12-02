import 'package:equatable/equatable.dart';

import '../../core/constants/card_rarities.dart';

/// Une ligne du détail de [PackPointCost][pack_point_cost.dart] : les
/// cartes d'une même rareté à acheter dans la boutique de points de
/// booster (ex: 4 cartes deux losanges à 70 points, soit 280 points).
class PackPointCostLine extends Equatable {
  const PackPointCostLine({
    required this.rarity,
    required this.unitPrice,
    required this.count,
  });

  final CardRarity rarity;

  /// Prix d'une carte de cette rareté, en points.
  final int unitPrice;

  /// Nombre de cartes de cette rareté à acheter.
  final int count;

  /// Prix de toutes les cartes de la ligne.
  int get subtotal => unitPrice * count;

  @override
  List<Object?> get props => [rarity, unitPrice, count];
}
