import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/constants/app_constants.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/utils/app_logger.dart';
import '../../models/card_model.dart';
import '../../models/card_set_model.dart';
import '../../models/set_pull_rates_model.dart';

/// Accès au référentiel distant de cartes.
///
/// Ne connaît rien de la possession des cartes : c'est strictement
/// le catalogue distant, tel que décrit dans le README.
///
/// S'appuie sur `pokemon-tcg-pocket-database`
/// (https://github.com/flibustier/pokemon-tcg-pocket-database),
/// des fichiers JSON statiques servis par jsDelivr, plutôt que sur
/// TCGdex : ce dernier ne modélisait pas la répartition des cartes
/// par booster à l'intérieur d'un set, une donnée que ce jeu-ci
/// fournit nativement (`sets.json.packs`, `packs` de chaque carte).
/// Cinq fichiers suffisent à tout récupérer : `sets.json`,
/// `cards.json` (toutes les cartes), `cards.extra.json` (type,
/// élément et PV), `cards.fr.json` (noms français) et `pullRates.json`
/// (probabilités de tirage des boosters).
abstract class CardRemoteDataSource {
  /// Récupère tous les sets TCG Pocket, tous groupes de série
  /// confondus.
  Future<List<CardSetModel>> fetchCardSets();

  /// Récupère l'intégralité des cartes, tous sets confondus. Le
  /// tri par set est fait par l'appelant (voir
  /// `CardRepositoryImpl.syncCardCatalog`), qui a besoin des deux
  /// listes de toute façon pour associer chaque carte au nom de
  /// son set.
  Future<List<CardModel>> fetchAllCards();

  /// Récupère les noms français des cartes depuis `cards.fr.json`,
  /// indexés comme les identifiants de carte : `"set-numéro"` (ex:
  /// `"A1-1"`). Seul le nom est lu, le reste du fichier doublonne
  /// `cards.json`. Une carte absente du fichier n'a pas d'entrée.
  Future<Map<String, String>> fetchFrenchCardNames();

  /// Récupère les probabilités de tirage des boosters, un élément par
  /// set présent dans `pullRates.json`.
  Future<List<SetPullRatesModel>> fetchPullRates();
}

class CardRemoteDataSourceImpl implements CardRemoteDataSource {
  const CardRemoteDataSourceImpl(this._client);

  final http.Client _client;

  @override
  Future<List<CardSetModel>> fetchCardSets() async {
    final uri = Uri.parse('${AppConstants.pocketDatabaseBaseUrl}/sets.json');
    final response = await _get(uri);
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    // sets.json groupe les sets par série ({"A": [...], "B": [...]}) :
    // on aplatit pour l'affichage, mais en gardant la clé de groupe
    // (voir CardSetModel.seriesId) pour le filtre par série.
    return body.entries.expand((entry) {
      final seriesId = entry.key;
      final sets = (entry.value as List<dynamic>).cast<Map<String, dynamic>>();
      return sets.map((json) => CardSetModel.fromJson(json, seriesId: seriesId));
    }).toList();
  }

  /// La liste des cartes vient toujours de `cards.json`, et
  /// `cards.extra.json` ne sert qu'à compléter le type, l'élément et
  /// les PV des cartes qui y figurent (croisement par set et numéro,
  /// sans jointure O(n²)).
  ///
  /// `cards.extra.json` ne suffit pas comme liste : le mainteneur le
  /// complète après `cards.json`. À la sortie de C2, il ne contenait
  /// que 5 cartes de l'extension sur 132, et la synchronisation
  /// n'affichait que celles-là. Une carte absente de
  /// `cards.extra.json` est quand même synchronisée, avec un type
  /// inconnu et sans PV ; elle les reçoit à la synchronisation qui
  /// suit la mise à jour du fichier.
  ///
  /// Chaque fichier est lu sur la branche `main` du dépôt GitHub,
  /// avec repli sur npm (voir [_fetchFlatCardFile]). Seul l'échec des
  /// deux sources pour `cards.json` fait échouer la synchronisation :
  /// sans `cards.extra.json`, les cartes arrivent sans leurs détails.
  @override
  Future<List<CardModel>> fetchAllCards() async {
    final cards = await _fetchFlatCardFile('cards.json');
    final extraByKey = await _fetchExtraByKey();
    return cards
        .map((raw) => _cardFromExtra(raw, extraByKey[_keyOf(raw)]))
        .toList();
  }

  /// Détails des cartes indexés par `"set-numéro"`. Renvoie une table
  /// vide (avec un avertissement) si `cards.extra.json` est
  /// indisponible sur GitHub comme sur npm, pour ne pas bloquer la
  /// synchronisation des cartes elles-mêmes.
  Future<Map<String, Map<String, dynamic>>> _fetchExtraByKey() async {
    try {
      final extra = await _fetchFlatCardFile('cards.extra.json');
      return {for (final raw in extra) _keyOf(raw): raw};
    } on ServerException catch (e) {
      AppLogger.log(
        'WARNING',
        'cards.extra.json indisponible, cartes synchronisées sans type '
            'ni PV : $e',
      );
      return const {};
    }
  }

  /// Lit [fileName] sur la branche `main` du dépôt GitHub (voir
  /// [AppConstants.pocketDatabaseGithubBaseUrl]), puis sur npm (figé
  /// en 2.x) si GitHub ne répond pas ou si le fichier n'a plus le
  /// format plat attendu (voir [_isFlatCardList]). La branche `main`
  /// suit le dépôt au fil de l'eau, elle recevra donc une éventuelle
  /// version majeure avant npm. Lève une [ServerException] si aucune
  /// des deux sources ne fournit un fichier exploitable.
  Future<List<Map<String, dynamic>>> _fetchFlatCardFile(
    String fileName,
  ) async {
    final githubUri =
        Uri.parse('${AppConstants.pocketDatabaseGithubBaseUrl}/$fileName');
    try {
      final decoded = jsonDecode((await _get(githubUri)).body);
      if (decoded is List<dynamic> && _isFlatCardList(decoded)) {
        return decoded.cast<Map<String, dynamic>>();
      }
      AppLogger.log(
        'WARNING',
        '$fileName au format inattendu sur GitHub '
            '(nouvelle version majeure ?), repli sur npm.',
      );
    } on Exception catch (e) {
      AppLogger.log(
        'WARNING',
        '$fileName indisponible sur GitHub, repli sur npm : $e',
      );
    }

    final npmUri =
        Uri.parse('${AppConstants.pocketDatabaseBaseUrl}/$fileName');
    final Object? decoded;
    try {
      decoded = jsonDecode((await _get(npmUri)).body);
    } on FormatException {
      throw ServerException('$fileName illisible sur npm.');
    }
    if (decoded is List<dynamic> && _isFlatCardList(decoded)) {
      return decoded.cast<Map<String, dynamic>>();
    }
    throw ServerException('$fileName au format inattendu sur npm.');
  }

  /// Clé de croisement entre les fichiers de cartes, identique à
  /// l'identifiant de [CardModel] : `"set-numéro"`.
  static String _keyOf(Map<String, dynamic> raw) =>
      '${raw['set']}-${raw['number']}';

  /// Vrai si [cards] suit le format plat de la version 2 du
  /// référentiel : une entrée par impression, avec `set` (texte) et
  /// `number` (nombre) à la racine. [CardModel.fromJson] lit ces deux
  /// champs sans contrôle ; une valeur absente y lèverait une
  /// `TypeError`, qui n'est pas une `Exception` et échapperait donc au
  /// repli sur npm. La version 3 envisagée regroupe les réimpressions
  /// sous un tableau `sets`, sans `set` à la racine : ce contrôle la
  /// détecte et bascule sur npm, figé en 2.x.
  static bool _isFlatCardList(List<dynamic> cards) {
    return cards.isNotEmpty &&
        cards.every(
          (raw) =>
              raw is Map<String, dynamic> &&
              raw['set'] is String &&
              raw['number'] is num,
        );
  }

  /// Carte construite à partir de ses champs de base ([base] : set,
  /// numéro, nom, rareté, boosters, lus dans `cards.json`) et de ses
  /// détails ([extra] : type, élément, PV, lus dans
  /// `cards.extra.json`). [extra] à `null` laisse ces détails vides.
  static CardModel _cardFromExtra(
    Map<String, dynamic> base,
    Map<String, dynamic>? extra,
  ) {
    return CardModel.fromJson(
      base,
      category: extra?['type'] as String?,
      element: extra?['element'] as String?,
      hp: (extra?['health'] as num?)?.toInt(),
    );
  }

  /// Même stratégie que [fetchAllCards] : la branche `main` du dépôt
  /// GitHub d'abord, la version npm (figée en 2.x) en repli, y compris
  /// quand le fichier GitHub n'a plus le format plat attendu (voir
  /// [_isFlatCardList]). Lève une [ServerException] si aucune des deux
  /// ne répond, ou une `FormatException` si le fichier npm n'a pas le
  /// format attendu : à l'appelant de décider si c'est bloquant (ça ne
  /// l'est pas, voir `CardRepositoryImpl`).
  @override
  Future<Map<String, String>> fetchFrenchCardNames() async {
    final githubUri = Uri.parse(
      '${AppConstants.pocketDatabaseGithubBaseUrl}/cards.fr.json',
    );
    try {
      return _frenchNamesFrom(jsonDecode((await _get(githubUri)).body));
    } on Exception catch (e) {
      AppLogger.log(
        'WARNING',
        'cards.fr.json indisponible ou au format inattendu sur GitHub, '
            'repli sur npm : $e',
      );
    }
    final npmUri =
        Uri.parse('${AppConstants.pocketDatabaseBaseUrl}/cards.fr.json');
    return _frenchNamesFrom(jsonDecode((await _get(npmUri)).body));
  }

  /// Table `"set-numéro"` → nom, à partir du contenu décodé de
  /// `cards.fr.json`. Même contrôle de format que pour
  /// `cards.json` ([_isFlatCardList]) : un fichier au format
  /// d'une autre version majeure lève une `FormatException` plutôt que
  /// de renvoyer une table vide sans le signaler. Les entrées sans nom
  /// sont ignorées.
  static Map<String, String> _frenchNamesFrom(Object? decoded) {
    if (decoded is! List<dynamic> || !_isFlatCardList(decoded)) {
      throw const FormatException('cards.fr.json au format inattendu.');
    }
    final names = <String, String>{};
    for (final raw in decoded.cast<Map<String, dynamic>>()) {
      final name = raw['name'];
      if (name is String) {
        names[_keyOf(raw)] = name;
      }
    }
    return names;
  }

  @override
  Future<List<SetPullRatesModel>> fetchPullRates() async {
    final uri =
        Uri.parse('${AppConstants.pocketDatabaseBaseUrl}/pullRates.json');
    final body = jsonDecode((await _get(uri)).body) as Map<String, dynamic>;
    return [
      for (final entry in body.entries)
        if (entry.value is Map<String, dynamic>)
          SetPullRatesModel.fromJson(
            entry.key,
            entry.value as Map<String, dynamic>,
          ),
    ];
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      final response = await _client.get(uri);
      if (response.statusCode != 200) {
        throw ServerException(
          'Le référentiel de cartes a répondu ${response.statusCode} pour $uri.',
        );
      }
      return response;
    } on ServerException {
      rethrow;
    } on Exception {
      throw const ServerException();
    }
  }
}
