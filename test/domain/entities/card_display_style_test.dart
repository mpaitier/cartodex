import 'package:cartodex/domain/entities/card_display_style.dart';
import 'package:cartodex/domain/entities/secondary_card_style.dart';
import 'package:cartodex/domain/entities/unowned_card_style.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CardDisplayStyle', () {
    test('les réglages par défaut reprennent le rendu historique', () {
      expect(CardDisplayStyle.defaults.unowned, UnownedCardStyle.grayscale);
      expect(
        CardDisplayStyle.defaults.secondaryOnly,
        SecondaryCardStyle.bottomColored,
      );
      expect(CardDisplayStyle(), CardDisplayStyle.defaults);
    });

    test('les deux moitiés colorées sont toujours permises', () {
      for (final unowned in UnownedCardStyle.values) {
        final style = CardDisplayStyle(unowned: unowned);
        expect(style.allows(SecondaryCardStyle.bottomColored), isTrue);
        expect(style.allows(SecondaryCardStyle.topColored), isTrue);
      }
    });

    test('le grisé secondaire demande le numéro pour les non possédées', () {
      expect(
        CardDisplayStyle(unowned: UnownedCardStyle.number)
            .allows(SecondaryCardStyle.grayscale),
        isTrue,
      );
      expect(
        CardDisplayStyle(unowned: UnownedCardStyle.grayscale)
            .allows(SecondaryCardStyle.grayscale),
        isFalse,
      );
    });

    test('une combinaison interdite retombe sur la moitié basse', () {
      final style = CardDisplayStyle(
        unowned: UnownedCardStyle.grayscale,
        secondaryOnly: SecondaryCardStyle.grayscale,
      );
      expect(style.secondaryOnly, SecondaryCardStyle.bottomColored);
    });

    test('copyWith applique la même règle', () {
      final style = CardDisplayStyle(
        unowned: UnownedCardStyle.number,
        secondaryOnly: SecondaryCardStyle.grayscale,
      );
      final back = style.copyWith(unowned: UnownedCardStyle.grayscale);
      expect(back.unowned, UnownedCardStyle.grayscale);
      expect(back.secondaryOnly, SecondaryCardStyle.bottomColored);
    });

    test('copyWith garde un choix permis', () {
      final style = CardDisplayStyle(
        secondaryOnly: SecondaryCardStyle.topColored,
      );
      final changed = style.copyWith(unowned: UnownedCardStyle.number);
      expect(changed.secondaryOnly, SecondaryCardStyle.topColored);
    });
  });
}
