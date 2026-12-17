import 'package:cartodex/core/images/pokemon_go_hub_images.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PokemonGoHubImages.elementIconUrl', () {
    expect(
      PokemonGoHubImages.elementIconUrl('grass'),
      'https://pocket.pokemongohub.net/tcg-pocket/icons/eng-grass.webp',
    );
  });
}
