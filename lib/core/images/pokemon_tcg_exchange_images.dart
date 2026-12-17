/// URLs des illustrations de cartes, logos de set et icônes de booster,
/// hébergés par pokemon-tcg.exchange, le site du référentiel
/// `pokemon-tcg-pocket-database` (https://cards.pokemon-tcg.exchange).
///
/// Les fichiers sont nommés d'après les données du référentiel
/// lui-même, sans table de correspondance ni conversion :
/// - carte : code de set et numéro tels quels, sans zéros de tête
///   (`B3b` n° 86 → `.../cards-by-set/B3b/86.webp`, `SP1` n° -1 →
///   `.../cards-by-set/SP1/-1.webp`) ;
/// - logo : code de set et région du jeu
///   (`.../sets/LOGO_expansion_C2_fr_FR.webp`) ;
/// - booster : nom du booster de `sets.json`
///   (`.../packs/Legend of the Silver Ocean.webp`). Aucun nom de
///   booster n'est partagé entre deux sets, le nom seul suffit.
///
/// Motifs relevés sur le code source du site (`site/src/lib/shared.ts`
/// du dépôt) et vérifiés le 17/12/2026 sur A1, B3b, B4, C1, C2, SP1,
/// PROMO-A et PROMO-B.
abstract final class PokemonTcgExchangeImages {
  /// CDN des illustrations de cartes.
  static const String cardsBaseUrl =
      'https://cdn.pokemon-tcg.exchange/images/cards-by-set';

  /// Logos de set et icônes de booster, servis par le site.
  static const String _siteImagesUrl =
      'https://cards.pokemon-tcg.exchange/images';

  /// Régions du jeu utilisées dans les noms de fichier des logos, par
  /// code de langue de l'application.
  static const Map<String, String> _logoRegions = {
    'en': 'en_US',
    'fr': 'fr_FR',
  };

  /// Les boosters promo (« Vol. 1 », « B Series Vol. 3 »...) n'ont pas
  /// d'image sur le site.
  static final RegExp _promoPackPattern = RegExp(r'Vol\. \d+$');

  /// L'illustration de la carte [number] du set [setId]. [number] peut
  /// être passé avec ou sans zéros de tête ("86", "086").
  static String cardUrl(String setId, String number) =>
      '$cardsBaseUrl/$setId/${_withoutLeadingZeros(number)}.webp';

  /// Le logo du set [setId] dans la langue [languageCode] (code ISO
  /// 639-1 de l'application). Une langue sans logo connu retombe sur
  /// l'anglais.
  static String setLogoUrl(String setId, String languageCode) {
    final region = _logoRegions[languageCode] ?? _logoRegions['en']!;
    return '$_siteImagesUrl/sets/LOGO_expansion_${setId}_$region.webp';
  }

  /// L'icône du booster [packName] (nom de `sets.json`), ou `null` pour
  /// un booster promo, que le site n'illustre pas. Les espaces du nom
  /// sont encodés (`%20`).
  static String? boosterUrl(String packName) {
    if (_promoPackPattern.hasMatch(packName)) return null;
    return '$_siteImagesUrl/packs/${Uri.encodeComponent(packName)}.webp';
  }

  static String _withoutLeadingZeros(String number) =>
      number.replaceFirst(RegExp(r'^0+(?=\d)'), '');
}
