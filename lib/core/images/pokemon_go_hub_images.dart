/// URLs des logos de set, icônes de booster et logos d'élément,
/// hébergés par Pokémon GO Hub (https://pocket.pokemongohub.net/en).
///
/// Le site n'applique aucune règle commune à ses fichiers : selon le
/// set, le logo s'appelle `LOGO_expansion_A1_en_US.webp`,
/// `megarising.webp` ou `paldean-wonders-logo.webp`, et le booster
/// `rots-booster.webp` pour « Ruler of the Skies ». Plutôt que de
/// deviner, chaque fichier est listé ici, relevé sur les pages
/// `/en/sets` et `/en/boosters` du site le 07/12/2026.
///
/// Les tables sont indexées par code de set (`A1`, `B4b`...) et, pour
/// un set à plusieurs boosters, par le nom du booster tel qu'écrit dans
/// `sets.json`. Un set ou un booster absent (nouvelle extension pas
/// encore ajoutée, boosters promo que le site n'illustre pas) donne
/// `null` : les widgets affichent alors leur icône de repli.
abstract final class PokemonGoHubImages {
  static const String _baseUrl = 'https://pocket.pokemongohub.net/tcg-pocket';
  static const String _setsUrl = '$_baseUrl/sets';
  static const String _boostersUrl = '$_baseUrl/boosters';
  static const String _iconsUrl = '$_baseUrl/icons';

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

  /// Icône du booster unique des sets qui n'en ont qu'un, par code de
  /// set.
  static const Map<String, String> _singleBoosterFiles = {
    'A1a': 'mythical-island-mew-booster.webp',
    'A2a': 'triumphant-light.webp',
    'A2b': 'shining-revelry.webp',
    'A3a': 'extradimensional-crisis.webp',
    'A3b': 'eevee-grove-booster.webp',
    'A4a': 'secluded-springs-booster.webp',
    'A4b': 'deluxe-pack.webp',
    'B1a': 'crimson-blaze.webp',
    'B2': 'fantastical-parade.webp',
    'B2a': 'paldean-wonders.webp',
    'B2b': 'mega-shine.webp',
    'B3': 'pulsing-aura-booster.webp',
    'B3a': 'paradox-drive.webp',
    'B3b': 'every-day-wonders-booster.webp',
    'B4': 'rots-booster.webp',
    'B4a': 'team-rockets-ambition-booster.webp',
    'B4b': 'deluxe-pack-mega-booster.webp',
    'SP1': 'first-partners.webp',
  };

  /// Icône de chaque booster des sets qui en ont plusieurs, par code de
  /// set puis par nom de booster (celui de `sets.json`).
  static const Map<String, Map<String, String>> _multiBoosterFiles = {
    'A1': {
      'Charizard': 'genetic-apex-charizard.webp',
      'Mewtwo': 'genetic-apex-mewtwo.webp',
      'Pikachu': 'genetic-apex-pikachu.webp',
    },
    'A2': {
      'Dialga': 'dialga-booster.webp',
      'Palkia': 'palkia-booster.webp',
    },
    'A3': {
      'Lunala': 'lunala-booster.webp',
      'Solgaleo': 'solgaleo-booster.webp',
    },
    'A4': {
      'Ho-Oh': 'ho-oh-booster.webp',
      'Lugia': 'lugia-booster.webp',
    },
    'B1': {
      'Mega Altaria': 'mega-altaria.webp',
      'Mega Blaziken': 'mega-blaziken.webp',
      'Mega Gyarados': 'mega-gyarados.webp',
    },
    'C1': {
      'Dual Fusion Mega Mewtwo X': 'dual-fusion-mega-mewtwo-x.webp',
      'Dual Fusion Pikachu': 'dual-fusion-pikachu.webp',
    },
  };

  /// Le logo du set [setId], ou `null` s'il n'est pas répertorié.
  static String? setLogoUrl(String setId) {
    final file = _setLogoFiles[setId];
    return file == null ? null : '$_setsUrl/$file';
  }

  /// L'icône d'un booster du set [setId] : celle de [packName] pour un
  /// set à plusieurs boosters, celle du booster unique du set quand
  /// [packName] est `null` ou absent des boosters multiples. `null`
  /// si rien n'est répertorié (boosters promo notamment).
  static String? boosterUrl(String setId, {String? packName}) {
    final multiFile =
        packName == null ? null : _multiBoosterFiles[setId]?[packName];
    final file = multiFile ?? _singleBoosterFiles[setId];
    return file == null ? null : '$_boostersUrl/$file';
  }

  /// Le logo de l'élément [elementName] ("grass", "fire"...). Le site
  /// nomme ces fichiers `eng-<élément>.webp`, avec les mêmes noms
  /// d'élément que le référentiel.
  static String elementIconUrl(String elementName) =>
      '$_iconsUrl/eng-$elementName.webp';
}
