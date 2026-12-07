/// Numéros de fichier ptcgpocket.gg pour les cartes que le référentiel
/// numérote autrement que le site.
///
/// Les trois Mew de « Special Pack: First Partners » portent les numéros
/// -1, -2 et -3 dans `cards.extra.json`, alors que ptcgpocket.gg les
/// range après les 27 autres cartes du set (`SP1-028` à `SP1-030`).
/// Correspondance vérifiée le 07/12/2026 en comparant les illustrations
/// des deux côtés.
///
/// Clé : code de set, puis numéro de la carte dans le référentiel (tel
/// que stocké dans `PokemonCard.localId`). Valeur : numéro du fichier
/// sur le site, déjà sur 3 chiffres.
abstract final class DotGgCardNumberOverrides {
  static const Map<String, Map<String, String>> _numbers = {
    'SP1': {
      '-1': '028', // Mew, fond bleu
      '-2': '029', // Mew, fond vert
      '-3': '030', // Mew, fond rouge
    },
  };

  /// Le numéro de fichier à utiliser pour la carte [number] du set
  /// [setId], ou `null` quand le numéro du référentiel convient.
  static String? of(String setId, String number) => _numbers[setId]?[number];
}
