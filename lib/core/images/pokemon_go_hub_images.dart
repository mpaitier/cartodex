/// URLs des logos d'élément (Plante, Feu...), hébergés par Pokémon GO
/// Hub (https://pocket.pokemongohub.net/en).
///
/// Seule image encore prise sur ce site : les cartes, logos de set et
/// icônes de booster viennent de pokemon-tcg.exchange (voir
/// `PokemonTcgExchangeImages`), qui ne publie pas les logos d'élément
/// sous forme d'images.
abstract final class PokemonGoHubImages {
  static const String _iconsUrl =
      'https://pocket.pokemongohub.net/tcg-pocket/icons';

  /// Le logo de l'élément [elementName] ("grass", "fire"...). Le site
  /// nomme ces fichiers `eng-<élément>.webp`, avec les mêmes noms
  /// d'élément que le référentiel.
  static String elementIconUrl(String elementName) =>
      '$_iconsUrl/eng-$elementName.webp';
}
