/// URLs des illustrations de cartes, hébergées par ptcgpocket.gg
/// (https://ptcgpocket.gg/cards/) sur son CDN `static.dotgg.gg`.
///
/// Le nom de fichier ne dépend que du code de set et du numéro de la
/// carte, tels qu'ils figurent déjà dans le référentiel : rien n'est
/// déduit du nom de la carte. Exemples :
/// - `A1` n° 1 → `.../card/A1-001.webp`
/// - `A2a` n° 23 → `.../card/A2a-023.webp` (casse du code conservée)
/// - `SP1` n° 1 → `.../card/SP1-001.webp` (Premiers Partenaires)
/// - `PROMO-B` n° 1 → `.../card/PROMO-B-001.webp`
abstract final class DotGgCardImages {
  static const String baseUrl = 'https://static.dotgg.gg/pokepocket/card';

  /// L'URL de la carte [number] du set [setId]. [number] peut être
  /// passé avec ou sans zéros de tête ("1", "001") : il est toujours
  /// complété à 3 chiffres.
  static String cardUrl(String setId, String number) {
    final trimmed = number.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    return '$baseUrl/$setId-${trimmed.padLeft(3, '0')}.webp';
  }
}
