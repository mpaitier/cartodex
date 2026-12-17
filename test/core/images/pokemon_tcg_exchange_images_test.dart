import 'package:cartodex/core/images/pokemon_tcg_exchange_images.dart';
import 'package:cartodex/data/models/card_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cards = 'https://cdn.pokemon-tcg.exchange/images/cards-by-set';
  const site = 'https://cards.pokemon-tcg.exchange/images';

  group('PokemonTcgExchangeImages.cardUrl', () {
    test('code de set et numéro tels quels', () {
      expect(
        PokemonTcgExchangeImages.cardUrl('C2', '107'),
        '$cards/C2/107.webp',
      );
    });

    test('casse du code conservée', () {
      expect(
        PokemonTcgExchangeImages.cardUrl('B3b', '86'),
        '$cards/B3b/86.webp',
      );
    });

    test('zéros de tête retirés', () {
      expect(
        PokemonTcgExchangeImages.cardUrl('B3b', '086'),
        '$cards/B3b/86.webp',
      );
    });

    test('promo', () {
      expect(
        PokemonTcgExchangeImages.cardUrl('PROMO-B', '8'),
        '$cards/PROMO-B/8.webp',
      );
    });

    test('numéro négatif (Mew de First Partners)', () {
      expect(
        PokemonTcgExchangeImages.cardUrl('SP1', '-1'),
        '$cards/SP1/-1.webp',
      );
    });
  });

  group('PokemonTcgExchangeImages.setLogoUrl', () {
    test('logo français', () {
      expect(
        PokemonTcgExchangeImages.setLogoUrl('C2', 'fr'),
        '$site/sets/LOGO_expansion_C2_fr_FR.webp',
      );
    });

    test('logo anglais', () {
      expect(
        PokemonTcgExchangeImages.setLogoUrl('B3a', 'en'),
        '$site/sets/LOGO_expansion_B3a_en_US.webp',
      );
    });

    test('langue inconnue : logo anglais', () {
      expect(
        PokemonTcgExchangeImages.setLogoUrl('A1', 'de'),
        '$site/sets/LOGO_expansion_A1_en_US.webp',
      );
    });
  });

  group('PokemonTcgExchangeImages.boosterUrl', () {
    test('espaces encodés', () {
      expect(
        PokemonTcgExchangeImages.boosterUrl('Ruler of the Skies'),
        '$site/packs/Ruler%20of%20the%20Skies.webp',
      );
    });

    test('booster de set à plusieurs boosters', () {
      expect(
        PokemonTcgExchangeImages.boosterUrl('Mewtwo'),
        '$site/packs/Mewtwo.webp',
      );
    });

    test('boosters promo sans image', () {
      expect(PokemonTcgExchangeImages.boosterUrl('Vol. 1'), isNull);
      expect(PokemonTcgExchangeImages.boosterUrl('B Series Vol. 12'), isNull);
    });
  });

  group('CardModel.fromJson imageUrl', () {
    test('construite depuis le set et le numéro', () {
      final card = CardModel.fromJson({
        'set': 'A2a',
        'number': 23,
        'name': 'Palkia',
      });
      expect(card.imageUrl, '$cards/A2a/23.webp');
    });
  });
}
