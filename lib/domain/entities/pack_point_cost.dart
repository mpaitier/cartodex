import 'package:equatable/equatable.dart';

import '../../core/constants/pack_point_prices.dart';
import 'pack_point_cost_line.dart';

/// Ce que coûterait, dans la boutique de points de booster,
/// l'achat d'un ensemble de cartes manquantes, détaillé par rareté
/// ([lines]).
///
/// Calculé par `PackPointCostCalculator`.
class PackPointCost extends Equatable {
  const PackPointCost({this.lines = const []});

  static const PackPointCost zero = PackPointCost();

  /// Une ligne par rareté présente, de la plus commune à la plus rare
  /// (ordre de `CardRarity.allTiers`). Jamais de ligne à 0 carte.
  final List<PackPointCostLine> lines;

  /// Somme des prix de toutes les cartes.
  int get points => lines.fold<int>(0, (sum, line) => sum + line.subtotal);

  /// Nombre de cartes prises en compte (celles qui ont un prix).
  int get cardCount => lines.fold<int>(0, (sum, line) => sum + line.count);

  /// Vrai quand il n'y a rien à acheter.
  bool get isZero => lines.isEmpty;

  /// Nombre de boosters à ouvrir pour gagner [points], arrondi à
  /// l'entier supérieur : avec 7 points à gagner, il faut 2 boosters
  /// et pas 1.
  int get boosterCount {
    const perBooster = PackPointPrices.pointsPerBooster;
    return (points + perBooster - 1) ~/ perBooster;
  }

  @override
  List<Object?> get props => [lines];
}
