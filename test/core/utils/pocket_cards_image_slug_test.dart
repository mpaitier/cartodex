import 'package:cartodex/core/utils/pocket_cards_image_slug.dart';
import 'package:cartodex/data/models/card_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PocketCardsImageSlug.fromSetCode', () {
    test('un set classique passe simplement en minuscules', () {
      expect(PocketCardsImageSlug.fromSetCode('A1'), 'a1');
      expect(PocketCardsImageSlug.fromSetCode('B2a'), 'b2a');
    });

    test('les promos sont abrégées en p + lettre de série', () {
      expect(PocketCardsImageSlug.fromSetCode('PROMO-A'), 'pa');
      expect(PocketCardsImageSlug.fromSetCode('PROMO-B'), 'pb');
      expect(PocketCardsImageSlug.fromSetCode('PROMO-C'), 'pc');
    });
  });

  group('PocketCardsImageSlug.fromCardName', () {
    test('les accents sont ramenés à la lettre de base', () {
      expect(
        PocketCardsImageSlug.fromCardName('A2b-70', 'Pokémon Center Lady'),
        'pokemon-center-lady',
      );
      expect(PocketCardsImageSlug.fromCardName('X-1', 'Flabébé'), 'flabebe');
    });

    test('une majuscule accentuée garde le découpage camelCase', () {
      expect(
        PocketCardsImageSlug.fromCardName('X-1', 'TealÉclair'),
        'teal-eclair',
      );
    });

    test('les noms sans accent sont inchangés', () {
      expect(
        PocketCardsImageSlug.fromCardName('X-1', "Team Rocket's Moltres ex"),
        'team-rockets-moltres-ex',
      );
      expect(PocketCardsImageSlug.fromCardName('X-1', 'Porygon2'), 'porygon-2');
    });

    test('les symboles de genre deviennent un suffixe -f / -m', () {
      expect(
        PocketCardsImageSlug.fromCardName('A4-223', 'Nidoran♀'),
        'nidoran-f',
      );
      expect(
        PocketCardsImageSlug.fromCardName('A4-226', 'Nidoran♂'),
        'nidoran-m',
      );
    });

    test('les corrections manuelles passent avant la conversion', () {
      expect(
        PocketCardsImageSlug.fromCardName('A2a-23', 'Palkia'),
        'origin-forme-palkia',
      );
      expect(
        PocketCardsImageSlug.fromCardName('A2a-60', 'Dialga'),
        'origin-forme-dialga',
      );
    });

    test('une correction ne touche que sa carte', () {
      expect(PocketCardsImageSlug.fromCardName('A2-1', 'Palkia'), 'palkia');
    });
  });

  group('PocketCardsImageSlug.fromBoosterName', () {
    test('le nom du set préfixe celui du booster', () {
      expect(
        PocketCardsImageSlug.fromBoosterName('Genetic Apex', 'Mewtwo'),
        'genetic-apex-mewtwo',
      );
      expect(
        PocketCardsImageSlug.fromBoosterName('Wisdom of Sea and Sky', 'Ho-Oh'),
        'wisdom-of-sea-and-sky-ho-oh',
      );
    });

    test('le "Mega " de tête du booster est retiré', () {
      expect(
        PocketCardsImageSlug.fromBoosterName('Mega Rising', 'Mega Blaziken'),
        'mega-rising-blaziken',
      );
    });

    test('le nom du set répété dans le booster est retiré', () {
      expect(
        PocketCardsImageSlug.fromBoosterName(
          'Dual Fusion',
          'Dual Fusion Pikachu',
        ),
        'dual-fusion-pikachu',
      );
    });

    test('les corrections manuelles passent avant les règles', () {
      expect(
        PocketCardsImageSlug.fromBoosterName(
          'Dual Fusion',
          'Dual Fusion Mega Mewtwo X',
        ),
        'dual-fusion-mewtwo',
      );
    });

    test('un booster au nom du set donne le slug du set', () {
      expect(
        PocketCardsImageSlug.fromBoosterName(
          'Ruler of the Skies',
          'Ruler of the Skies',
        ),
        'ruler-of-the-skies',
      );
    });
  });

  group('CardModel.fromJson imageUrl', () {
    test('carte au nom accentué', () {
      final card = CardModel.fromJson({
        'set': 'A2b',
        'number': 70,
        'name': 'Pokémon Center Lady',
      });
      expect(
        card.imageUrl,
        'https://pocketcards.net/images/cards/pokemon-center-lady-a2b-070.webp',
      );
    });

    test('carte promo', () {
      final card = CardModel.fromJson({
        'set': 'PROMO-B',
        'number': 8,
        'name': 'Psyduck',
      });
      expect(
        card.imageUrl,
        'https://pocketcards.net/images/cards/psyduck-pb-008.webp',
      );
    });

    test('carte de set classique inchangée', () {
      final card = CardModel.fromJson({
        'set': 'A1',
        'number': 1,
        'name': 'Bulbasaur',
      });
      expect(
        card.imageUrl,
        'https://pocketcards.net/images/cards/bulbasaur-a1-001.webp',
      );
    });
  });
}