/// URLs des logos de set, hébergés par Pokémon GO Hub
/// (https://pocket.pokemongohub.net/en).
///
/// Le site n'applique aucune règle commune à ses fichiers : selon le
/// set, le logo s'appelle `LOGO_expansion_A1_en_US.webp`,
/// `megarising.webp` ou `paldean-wonders-logo.webp`. Plutôt que de
/// deviner, chaque fichier est listé ici, relevé sur la page `/en/sets`
/// du site le 07/12/2026.
///
/// La table est indexée par code de set (`A1`, `B4b`...). Un set absent
/// (nouvelle extension pas encore ajoutée) donne `null` : le widget
/// affiche alors son icône de repli.
abstract final class PokemonGoHubImages {
  static const String _baseUrl = 'https://pocket.pokemongohub.net/tcg-pocket';
  static const String _setsUrl = '$_baseUrl/sets';

  /// Logo de chaque set, par code de set.
  static const Map<String, String> _setLogoFiles = {
    'A1': 'LOGO_expansion_A1_en_US.webp',
    'A1a': 'LOGO_expansion_A1a_en_US.webp',
    'A2': 'LOGO_expansion_A2_en_US.webp',
    'A2a': 'LOGO_expansion_A2a_en_US.webp',
    'A2b': 'LOGO_expansion_A2b_en_US.webp',
    'A3': 'LOGO_expansion_A3_en_US.webp',
    'A3a': 'LOGO_expansion_A3a_en_US.webp',
    'A3b': 'LOGO_expansion_A3b_en_US.webp',
    'A4': 'LOGO_expansion_A4_en_US.webp',
    'A4a': 'LOGO_expansion_A4a_en_US.webp',
    'A4b': 'deluxepackex.webp',
    'PROMO-A': 'LOGO_expansion_PROMO-A_en_US.webp',
    'B1': 'megarising.webp',
    'B1a': 'crimson-blaze.webp',
    'B2': 'LOGO_expansion_B2_en_US.webp',
    'B2a': 'paldean-wonders-logo.webp',
    'B2b': 'LOGO_expansion_B2b_en_US.webp',
    'B3': 'pulsing-aura.webp',
    'B3a': 'LOGO_expansion_B3a_en_US.webp',
    'B3b': 'everydaywonders-logo.webp',
    'B4': 'ruleroftheskies.webp',
    'B4a': 'LOGO_expansion_B4a_en_US.webp',
    'B4b': 'deluxe-pack-mega-logo.webp',
    'PROMO-B': 'promo-b.webp',
    'C1': 'dual-fusion-logo.webp',
    'PROMO-C': 'promo-c-logo.webp',
    'SP1': 'first-partners-logo.webp',
  };

  /// Le logo du set [setId], ou `null` s'il n'est pas répertorié.
  static String? setLogoUrl(String setId) {
    final file = _setLogoFiles[setId];
    return file == null ? null : '$_setsUrl/$file';
  }
}
