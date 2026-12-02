import 'package:flutter/widgets.dart';

/// Découpe le triangle situé sous la diagonale qui va du coin haut
/// gauche au coin bas droit : les coins haut gauche, bas gauche et bas
/// droit. Complément exact de
/// [UpperDiagonalClipper][upper_diagonal_clipper.dart].
///
/// Utilisé par [DiagonalGrayscaleSplit][diagonal_grayscale_split.dart]
/// pour ne griser que cette moitié du widget.
class LowerDiagonalClipper extends CustomClipper<Path> {
  const LowerDiagonalClipper();

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  /// La forme ne dépend que de la taille, déjà prise en compte par
  /// Flutter à chaque changement : rien d'autre à surveiller.
  @override
  bool shouldReclip(covariant LowerDiagonalClipper oldClipper) => false;
}
