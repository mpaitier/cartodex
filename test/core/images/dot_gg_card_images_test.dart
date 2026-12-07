import 'package:cartodex/core/images/dot_gg_card_images.dart';
import 'package:cartodex/data/models/card_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DotGgCardImages.cardUrl', () {
    test('complète le numéro à 3 chiffres', () {
      expect(
        DotGgCardImages.cardUrl('A1', '1'),
        'https://static.dotgg.gg/pokepocket/card/A1-001.webp',
      );
    });

    test('garde la casse du code de set', () {
      expect(
        DotGgCardImages.cardUrl('A2a', '23'),
        'https://static.dotgg.gg/pokepocket/card/A2a-023.webp',
      );
    });

    test('accepte un numéro déjà complété', () {
      expect(
        DotGgCardImages.cardUrl('B3b', '086'),
        'https://static.dotgg.gg/pokepocket/card/B3b-086.webp',
      );
    });

    test('set spécial et promo gardent leur code complet', () {
      expect(
        DotGgCardImages.cardUrl('SP1', '1'),
        'https://static.dotgg.gg/pokepocket/card/SP1-001.webp',
      );
      expect(
        DotGgCardImages.cardUrl('PROMO-B', '1'),
        'https://static.dotgg.gg/pokepocket/card/PROMO-B-001.webp',
      );
    });

    test('Mew de Premiers Partenaires renumérotés', () {
      expect(
        DotGgCardImages.cardUrl('SP1', '-1'),
        'https://static.dotgg.gg/pokepocket/card/SP1-028.webp',
      );
      expect(
        DotGgCardImages.cardUrl('SP1', '-2'),
        'https://static.dotgg.gg/pokepocket/card/SP1-029.webp',
      );
      expect(
        DotGgCardImages.cardUrl('SP1', '-3'),
        'https://static.dotgg.gg/pokepocket/card/SP1-030.webp',
      );
    });
  });

  group('CardModel.fromJson imageUrl', () {
    test('ne dépend plus du nom de la carte', () {
      final card = CardModel.fromJson({
        'set': 'A2a',
        'number': 23,
        'name': 'Palkia',
      });
      expect(
        card.imageUrl,
        'https://static.dotgg.gg/pokepocket/card/A2a-023.webp',
      );
    });
  });
}
