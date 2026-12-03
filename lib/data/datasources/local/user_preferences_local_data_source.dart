import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/exceptions.dart';

/// Accès au stockage clé/valeur de l'appareil (`shared_preferences`)
/// pour les réglages d'affichage de l'utilisateur.
///
/// Ne manipule que des chaînes : la conversion vers les types du
/// domaine (et le repli quand une valeur n'est plus reconnue) se fait
/// dans [UserPreferencesRepositoryImpl][../../repositories/user_preferences_repository_impl.dart].
/// Lève des [CacheException] en cas d'erreur, comme les autres
/// datasources locaux.
abstract class UserPreferencesLocalDataSource {
  /// Nom du critère de tri de la liste des comptes, ou `null` s'il
  /// n'a jamais été enregistré.
  Future<String?> getAccountsSortOption();

  Future<void> saveAccountsSortOption(String value);

  /// Nom de la langue d'affichage, ou `null` si elle n'a jamais été
  /// enregistrée.
  Future<String?> getAppLanguage();

  Future<void> saveAppLanguage(String value);

  /// Nom du rendu des cartes non possédées, ou `null` s'il n'a jamais
  /// été enregistré.
  Future<String?> getUnownedCardStyle();

  Future<void> saveUnownedCardStyle(String value);

  /// Nom du rendu des cartes possédées seulement par un compte
  /// secondaire, ou `null` s'il n'a jamais été enregistré.
  Future<String?> getSecondaryCardStyle();

  Future<void> saveSecondaryCardStyle(String value);

  /// Affichage du bandeau de coût en points de booster dans le détail
  /// d'un set, ou `null` s'il n'a jamais été enregistré.
  Future<bool?> getShowPackPointCost();

  Future<void> saveShowPackPointCost(bool value);

  /// Dates des synchronisations cloud de [userId], au format ISO 8601,
  /// ou `null` si aucune n'a jamais été enregistrée.
  Future<List<String>?> getSyncHistory(String userId);

  Future<void> saveSyncHistory(String userId, List<String> values);
}

class UserPreferencesLocalDataSourceImpl
    implements UserPreferencesLocalDataSource {
  const UserPreferencesLocalDataSourceImpl(this._preferences);

  final SharedPreferencesAsync _preferences;

  /// Clé du critère de tri des comptes. Ne jamais la renommer : les
  /// choix déjà enregistrés seraient perdus.
  static const String _accountsSortOptionKey = 'accounts_sort_option';

  /// Clé de la langue d'affichage. Même règle : ne jamais la renommer.
  static const String _appLanguageKey = 'app_language';

  /// Clés des deux réglages d'affichage des cartes. Même règle : ne
  /// jamais les renommer.
  static const String _unownedCardStyleKey = 'unowned_card_style';
  static const String _secondaryCardStyleKey = 'secondary_card_style';

  /// Clé de l'affichage du bandeau de coût en points de booster. Même
  /// règle : ne jamais la renommer.
  static const String _showPackPointCostKey = 'show_pack_point_cost';

  /// Préfixe de la clé de l'historique des synchronisations, suivi de
  /// l'identifiant du compte applicatif : chaque compte connecté sur
  /// l'appareil a son propre quota.
  static const String _syncHistoryKeyPrefix = 'sync_history_';

  @override
  Future<String?> getAccountsSortOption() async {
    try {
      return await _preferences.getString(_accountsSortOptionKey);
    } on Exception catch (e) {
      throw CacheException('Échec de la lecture du tri des comptes : $e');
    }
  }

  @override
  Future<void> saveAccountsSortOption(String value) async {
    try {
      await _preferences.setString(_accountsSortOptionKey, value);
    } on Exception catch (e) {
      throw CacheException(
        "Échec de l'enregistrement du tri des comptes : $e",
      );
    }
  }

  @override
  Future<String?> getAppLanguage() async {
    try {
      return await _preferences.getString(_appLanguageKey);
    } on Exception catch (e) {
      throw CacheException('Échec de la lecture de la langue : $e');
    }
  }

  @override
  Future<void> saveAppLanguage(String value) async {
    try {
      await _preferences.setString(_appLanguageKey, value);
    } on Exception catch (e) {
      throw CacheException("Échec de l'enregistrement de la langue : $e");
    }
  }

  @override
  Future<String?> getUnownedCardStyle() async {
    try {
      return await _preferences.getString(_unownedCardStyleKey);
    } on Exception catch (e) {
      throw CacheException(
        'Échec de la lecture du style des cartes non possédées : $e',
      );
    }
  }

  @override
  Future<void> saveUnownedCardStyle(String value) async {
    try {
      await _preferences.setString(_unownedCardStyleKey, value);
    } on Exception catch (e) {
      throw CacheException(
        "Échec de l'enregistrement du style des cartes non possédées : $e",
      );
    }
  }

  @override
  Future<String?> getSecondaryCardStyle() async {
    try {
      return await _preferences.getString(_secondaryCardStyleKey);
    } on Exception catch (e) {
      throw CacheException(
        'Échec de la lecture du style des cartes secondaires : $e',
      );
    }
  }

  @override
  Future<void> saveSecondaryCardStyle(String value) async {
    try {
      await _preferences.setString(_secondaryCardStyleKey, value);
    } on Exception catch (e) {
      throw CacheException(
        "Échec de l'enregistrement du style des cartes secondaires : $e",
      );
    }
  }

  @override
  Future<bool?> getShowPackPointCost() async {
    try {
      return await _preferences.getBool(_showPackPointCostKey);
    } on Exception catch (e) {
      throw CacheException(
        "Échec de la lecture de l'affichage du coût en points : $e",
      );
    }
  }

  @override
  Future<void> saveShowPackPointCost(bool value) async {
    try {
      await _preferences.setBool(_showPackPointCostKey, value);
    } on Exception catch (e) {
      throw CacheException(
        "Échec de l'enregistrement de l'affichage du coût en points : $e",
      );
    }
  }

  @override
  Future<List<String>?> getSyncHistory(String userId) async {
    try {
      return await _preferences.getStringList(_syncHistoryKeyPrefix + userId);
    } on Exception catch (e) {
      throw CacheException(
        "Échec de la lecture de l'historique des synchronisations : $e",
      );
    }
  }

  @override
  Future<void> saveSyncHistory(String userId, List<String> values) async {
    try {
      await _preferences.setStringList(_syncHistoryKeyPrefix + userId, values);
    } on Exception catch (e) {
      throw CacheException(
        "Échec de l'enregistrement de l'historique des synchronisations : $e",
      );
    }
  }
}
