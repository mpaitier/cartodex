import 'package:flutter/widgets.dart';

import '../../../core/theme/app_color_filters.dart';
import '../../../core/widgets/diagonal_grayscale_split.dart';
import '../../../core/widgets/diagonal_half.dart';
import '../../../domain/entities/secondary_card_style.dart';

/// Applique à l'illustration [child] le grisage qui correspond à sa
/// possession :
/// - possédée par le compte principal : rien ;
/// - possédée seulement par un compte secondaire ([secondaryOnly]) :
///   selon [secondaryStyle], une moitié grisée en diagonale ou toute
///   l'illustration ;
/// - possédée par personne ([owned] faux) : toute l'illustration.
///
/// Le cas du numéro à la place de l'illustration (voir
/// `UnownedCardStyle.number`) se décide avant, chez l'appelant : ce
/// widget ne fait que griser.
///
/// Partagé par la grille d'un set (`CardGridItem`) et l'aperçu des
/// paramètres (`CardStylePreview`), pour que l'aperçu montre exactement
/// le rendu de la grille. Même contrainte que [DiagonalGrayscaleSplit] :
/// [child] peut être dessiné deux fois, il doit se contenter de
/// dessiner.
class CardOwnershipFilter extends StatelessWidget {
  const CardOwnershipFilter({
    required this.owned,
    required this.secondaryOnly,
    required this.secondaryStyle,
    required this.child,
    super.key,
  });

  /// Possédée par au moins un compte, principal ou secondaire.
  final bool owned;

  /// Possédée par au moins un compte secondaire, mais pas par le
  /// compte principal.
  final bool secondaryOnly;

  final SecondaryCardStyle secondaryStyle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!owned) return _grayscale(child);
    if (!secondaryOnly) return child;
    switch (secondaryStyle) {
      case SecondaryCardStyle.bottomColored:
        return DiagonalGrayscaleSplit(child: child);
      case SecondaryCardStyle.topColored:
        return DiagonalGrayscaleSplit(
          grayscaleHalf: DiagonalHalf.lower,
          child: child,
        );
      case SecondaryCardStyle.grayscale:
        return _grayscale(child);
    }
  }

  static Widget _grayscale(Widget image) {
    return ColorFiltered(
      colorFilter: AppColorFilters.grayscale,
      child: image,
    );
  }
}
