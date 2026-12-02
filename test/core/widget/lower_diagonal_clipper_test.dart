import 'package:cartodex/core/widgets/lower_diagonal_clipper.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LowerDiagonalClipper', () {
    final path = const LowerDiagonalClipper().getClip(const Size(100, 140));

    test('garde le triangle sous la diagonale', () {
      expect(path.contains(const Offset(10, 130)), isTrue);
      expect(path.contains(const Offset(40, 80)), isTrue);
    });

    test('laisse le triangle au-dessus de la diagonale', () {
      expect(path.contains(const Offset(90, 10)), isFalse);
      expect(path.contains(const Offset(60, 40)), isFalse);
    });
  });
}
