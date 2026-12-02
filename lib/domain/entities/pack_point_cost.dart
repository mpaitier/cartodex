import 'package:equatable/equatable.dart';

import '../../core/constants/pack_point_prices.dart';

/// Ce que coûterait, dans la boutique de points de booster,
/// l'achat d'un ensemble de cartes manquantes.
///
/// - [points] : somme des prix des cartes ;
/// - [cardCount] : nombre de cartes prises en compte (celles qui ont
///   un prix).
///
/// Calculé par `PackPointCostCalculator`.
class PackPointCost extends Equatable {
  const PackPointCost({required this.points, required this.cardCount});

  static const PackPointCost zero = PackPointCost(points: 0, cardCount: 0);

  final int points;
  final int cardCount;

  /// Vrai quand il n'y a rien à acheter.
  bool get isZero => cardCount == 0;

  /// Nombre de boosters à ouvrir pour gagner [points], arrondi à
  /// l'entier supérieur : avec 7 points à gagner, il faut 2 boosters
  /// et pas 1.
  int get boosterCount {
    const perBooster = PackPointPrices.pointsPerBooster;
    return (points + perBooster - 1) ~/ perBooster;
  }

  @override
  List<Object?> get props => [points, cardCount];
}
