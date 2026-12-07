import '../../core/images/pokemon_go_hub_images.dart';
import '../../domain/entities/card_set.dart';

/// DTO du set de carte, tel que reçu depuis `sets.json`
/// (https://github.com/flibustier/pokemon-tcg-pocket-database) ou
/// relu depuis le cache local.
class CardSetModel extends CardSet {
  const CardSetModel({
    required super.id,
    required super.name,
    required super.totalCardCount,
    required super.seriesId,
    super.logoUrl,
    super.officialCardCount,
    super.packs,
  });

  /// `sets.json` regroupe les sets par série (clé "A", "B", ...) ;
  /// chaque élément individuel a cette forme :
  /// ```json
  /// {
  ///   "code": "A1",
  ///   "releaseDate": "2024-10-30",
  ///   "count": 286,
  ///   "name": { "en": "Genetic Apex", "fr": "Puissance Génétique", ... },
  ///   "packs": ["Charizard", "Mewtwo", "Pikachu"]
  /// }
  /// ```
  /// [seriesId] n'est pas dans l'objet lui-même : c'est la clé du
  /// groupe qui le contient dans `sets.json` (ex: "A"), fournie par
  /// l'appelant plutôt que par le JSON individuel du set — voir
  /// `CardRemoteDataSourceImpl.fetchCardSets`. `count` est absent
  /// pour certains sets (ex: "Promo B") : `totalCardCount` retombe
  /// alors à 0 ici, corrigé ensuite avec le vrai nombre de cartes
  /// synchronisées (voir `CardRepositoryImpl.syncCardCatalog`).
  ///
  /// [logoUrl] vient de la table de logos de Pokémon GO Hub, indexée
  /// par code de set (voir [PokemonGoHubImages.setLogoUrl]) : le
  /// référentiel ne fournit pas de logo. Reste `null` pour un set que
  /// la table ne connaît pas encore.
  factory CardSetModel.fromJson(
    Map<String, dynamic> json, {
    required String seriesId,
  }) {
    final id = json['code'] as String;
    final names = json['name'] as Map<String, dynamic>?;
    final name = (names?['en'] as String?) ?? id;
    return CardSetModel(
      id: id,
      name: name,
      totalCardCount: (json['count'] as num?)?.toInt() ?? 0,
      seriesId: seriesId,
      logoUrl: PokemonGoHubImages.setLogoUrl(id),
      packs: (json['packs'] as List<dynamic>?)?.cast<String>() ?? const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': id,
      'name': {'en': name},
      'count': totalCardCount,
      'packs': packs,
    };
  }
}