import 'package:cartodex/core/images/pokemon_go_hub_images.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const base = 'https://pocket.pokemongohub.net/tcg-pocket';

  group('PokemonGoHubImages.setLogoUrl', () {
    test('logo au format LOGO_expansion', () {
      expect(
        PokemonGoHubImages.setLogoUrl('A1'),
        '$base/sets/LOGO_expansion_A1_en_US.webp',
      );
    });

    test('logo au nom libre', () {
      expect(
        PokemonGoHubImages.setLogoUrl('B4'),
        '$base/sets/ruleroftheskies.webp',
      );
      expect(
        PokemonGoHubImages.setLogoUrl('SP1'),
        '$base/sets/first-partners-logo.webp',
      );
    });

    test('set inconnu', () {
      expect(PokemonGoHubImages.setLogoUrl('Z9'), isNull);
    });
  });
}
