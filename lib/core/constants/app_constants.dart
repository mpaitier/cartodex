/// Constantes globales de l'application, centralisées ici pour
/// éviter les chaînes de caractères éparpillées dans le code.
abstract class AppConstants {

  /// Référentiel publié sur npm, figé sur la version majeure 2 : sans
  /// numéro, jsDelivr servirait toujours la dernière version, et une
  /// 3.0 au format différent (réimpressions regroupées sous `sets`,
  /// proposé par le mainteneur) casserait la lecture des cartes dès la
  /// synchronisation suivante. `@2` reçoit les mises à jour 2.x, jamais
  /// la 3.0 : le passage à la 3 se fera par un changement explicite.
  static const String pocketDatabaseBaseUrl =
      'https://cdn.jsdelivr.net/npm/pokemon-tcg-pocket-database@2/dist';

  /// Même référentiel, lu directement sur la branche `main` de son
  /// dépôt GitHub (toujours via jsDelivr). Sert aux fichiers de cartes :
  /// `cards.json` (liste complète), `cards.extra.json` (type, élément,
  /// PV) et `cards.fr.json` (noms français). Le dépôt reçoit les
  /// nouvelles extensions avant npm, mais `cards.extra.json` y est
  /// complété plus tard que `cards.json` : à la sortie de C2, il n'en
  /// contenait que 5 cartes sur 132. La liste des cartes vient donc
  /// toujours de `cards.json`, et `cards.extra.json` ne fait que
  /// l'enrichir. npm reste le repli si GitHub ne répond pas ou si le
  /// format d'un fichier n'est plus celui attendu (voir
  /// `CardRemoteDataSourceImpl.fetchAllCards`). Une branche ne peut pas
  /// être figée sur une version majeure, d'où ce contrôle de format
  /// côté data source.
  static const String pocketDatabaseGithubBaseUrl =
      'https://cdn.jsdelivr.net/gh/flibustier/pokemon-tcg-pocket-database@main/dist';

  /// Carte d'exemple de l'aperçu des styles d'affichage, dans les
  /// paramètres (voir `CardStylePreview`) : Milotic ex, B3b n° 86.
  /// URL écrite en dur plutôt que reconstruite depuis le référentiel :
  /// l'aperçu s'affiche même avant la première synchronisation. Même
  /// source que les autres cartes (voir `PokemonTcgExchangeImages`).
  static const String cardStylePreviewImageUrl =
      'https://cdn.pokemon-tcg.exchange/images/cards-by-set/B3b/86.webp';

  /// Numéro de la carte d'exemple, affiché par l'aperçu du style
  /// « Numéro ».
  static const String cardStylePreviewNumber = '086';

  static const String databaseFileName = 'cartodex.sqlite';

  /// Longueur minimale d'un mot de passe, imposée par Firebase Auth.
  /// Partagée par l'écran de connexion et le formulaire de mot de passe
  /// des paramètres.
  static const int minPasswordLength = 6;
}
