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

  group('PokemonGoHubImages.boosterUrl', () {
    test('booster unique, retrouvé par le code du set', () {
      expect(
        PokemonGoHubImages.boosterUrl('B4'),
        '$base/boosters/rots-booster.webp',
      );
    });

    test('un booster parmi plusieurs, retrouvé par son nom', () {
      expect(
        PokemonGoHubImages.boosterUrl('A1', packName: 'Mewtwo'),
        '$base/boosters/genetic-apex-mewtwo.webp',
      );
      expect(
        PokemonGoHubImages.boosterUrl(
          'C1',
          packName: 'Dual Fusion Mega Mewtwo X',
        ),
        '$base/boosters/dual-fusion-mega-mewtwo-x.webp',
      );
    });

    test('nom de booster donné pour un set à booster unique', () {
      expect(
        PokemonGoHubImages.boosterUrl('SP1', packName: 'First Partners'),
        '$base/boosters/first-partners.webp',
      );
    });

    test('boosters promo sans image', () {
      expect(
        PokemonGoHubImages.boosterUrl('PROMO-A', packName: 'Vol. 1'),
        isNull,
      );
    });
  });

  test('PokemonGoHubImages.elementIconUrl', () {
    expect(
      PokemonGoHubImages.elementIconUrl('grass'),
      '$base/icons/eng-grass.webp',
    );
  });
}
