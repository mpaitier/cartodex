import 'package:equatable/equatable.dart';

import '../../../core/constants/card_rarities.dart';
import '../../../domain/entities/account.dart';
import '../../../domain/entities/card_kind.dart';
import '../../../domain/entities/pack_point_cost.dart';
import '../../../domain/entities/pokemon_card.dart';
import '../../../domain/services/pack_point_cost_calculator.dart';
import 'owner_cards_scope.dart';
import 'ownership_filter.dart';
import 'sharing_filter.dart';

/// Étape du cycle de vie de [SetDetailState].
enum SetDetailStatus {
  /// Aucun chargement n'a encore été déclenché.
  initial,

  /// Lecture des cartes du set et de la possession en cours.
  loading,

  /// Cartes chargées.
  loaded,

  /// Échec du chargement initial.
  error,
}

/// Sentinelle utilisée par [SetDetailState.copyWith] pour
/// distinguer "ne pas toucher à [SetDetailState.selectedPack]" (ou à
/// [SetDetailState.ownerFilterAccountId], ou à
/// [SetDetailState.secondaryFilterAccountId]) de "le remettre à
/// `null`" (qui est une valeur valide : "tous les boosters", "aucune
/// restriction", "tous les secondaires"). Un paramètre nommé nullable
/// ne peut pas porter cette distinction à lui seul.
const _unset = Object();

/// État affiché par l'écran de détail d'un set.
class SetDetailState extends Equatable {
  const SetDetailState({
    this.status = SetDetailStatus.initial,
    this.cards = const [],
    this.accounts = const [],
    this.ownershipByAccountId = const {},
    this.selectedPack,
    this.selectedRarities = const {},
    this.selectedKinds = const {},
    this.ownershipFilter = OwnershipFilter.all,
    this.secondaryFilterAccountId,
    this.ownerFilterAccountId,
    this.ownerCardsScope = OwnerCardsScope.extras,
    this.sharingFilter = SharingFilter.all,
    this.errorMessage,
  });

  final SetDetailStatus status;
  final List<PokemonCard> cards;

  /// Tous les comptes existants (principal et secondaires).
  final List<Account> accounts;

  /// Cartes possédées, par compte : `ownershipByAccountId[accountId]`
  /// donne les identifiants de cartes que ce compte possède (tous
  /// sets confondus, d'où l'intersection avec [cards] quand le
  /// calcul ne concerne que ce set).
  final Map<String, Set<String>> ownershipByAccountId;

  /// Booster actuellement sélectionné dans le filtre. `null`
  /// signifie "tous les boosters".
  final String? selectedPack;

  /// Raretés cochées dans le filtre. Vide signifie "toutes les
  /// raretés" — contrairement à [selectedPack], pas besoin de
  /// sentinelle ici : un ensemble vide est déjà la valeur "aucun
  /// filtre", jamais une valeur "ne pas toucher".
  final Set<CardRarity> selectedRarities;

  /// Types cochés dans le filtre par type (multi-sélection, voir
  /// [CardKind]). Vide signifie "tous les types", comme
  /// [selectedRarities].
  final Set<CardKind> selectedKinds;

  /// Filtre de possession courant (voir [OwnershipFilter]).
  final OwnershipFilter ownershipFilter;

  /// Compte secondaire choisi dans le sous-filtre, quand
  /// [ownershipFilter] vaut [OwnershipFilter.secondary]. `null`
  /// signifie "tous les secondaires". Pour la valeur réellement
  /// appliquée, voir [effectiveSecondaryFilterAccountId].
  final String? secondaryFilterAccountId;

  /// Compte dont on n'affiche que les cartes possédées. `null`
  /// signifie "aucune restriction" (cas normal). Fixé à l'ouverture
  /// de l'écran (voir `SetDetailStarted`), jamais modifié ensuite.
  final String? ownerFilterAccountId;

  /// Sur un écran restreint à un compte ([ownerFilterAccountId]) :
  /// seulement les cartes que ce compte a en plus du principal (défaut),
  /// ou toutes ses cartes. Pour la valeur réellement appliquée, voir
  /// [effectiveOwnerCardsScope].
  final OwnerCardsScope ownerCardsScope;

  /// Filtre de partage des cartes du compte suivi
  /// ([sharingFilterAccountId]) : toutes, uniques ou partagées. Pour la
  /// valeur réellement appliquée, voir [effectiveSharingFilter].
  final SharingFilter sharingFilter;

  final String? errorMessage;

  /// Le compte principal, s'il en existe un. `null` tant qu'aucun
  /// compte n'a été créé.
  Account? get primaryAccount {
    for (final account in accounts) {
      if (account.isPrimary) return account;
    }
    return null;
  }

  String? get primaryAccountId => primaryAccount?.id;

  List<Account> get secondaryAccounts =>
      accounts.where((account) => !account.isPrimary).toList();

  /// Les comptes secondaires qui possèdent au moins une carte de ce
  /// set : ce sont les seuls proposés dans le sous-filtre, une puce
  /// qui ne montrerait rien n'a pas d'intérêt.
  List<Account> get secondaryAccountsWithCards {
    final cardIds = cards.map((card) => card.id).toSet();
    return secondaryAccounts.where((account) {
      final owned = ownershipByAccountId[account.id] ?? const <String>{};
      return owned.any(cardIds.contains);
    }).toList();
  }

  /// Le sous-filtre réellement appliqué. Retombe sur `null` ("tous
  /// les secondaires") quand le compte choisi n'a plus de carte dans
  /// ce set (ex: on vient de lui retirer la dernière), ou quand il
  /// reste moins de deux comptes à départager : la barre est alors
  /// masquée et aucune puce ne pourrait expliquer la restriction.
  String? get effectiveSecondaryFilterAccountId {
    final id = secondaryFilterAccountId;
    if (id == null) return null;
    final candidates = secondaryAccountsWithCards;
    if (candidates.length <= 1) return null;
    return candidates.any((account) => account.id == id) ? id : null;
  }

  /// Les puces à proposer dans `OwnershipFilterBar`. Seul "Tous" tant
  /// qu'aucun compte principal n'existe (le filtre n'aurait rien à
  /// départager), et aussi quand l'écran est déjà restreint aux cartes
  /// d'un compte ([ownerFilterAccountId]) : la possession y est déjà
  /// fixée par la restriction. "Secondaires" n'est proposé que s'il
  /// existe au moins un compte secondaire.
  List<OwnershipFilter> get availableOwnershipFilters {
    if (primaryAccount == null || ownerFilterAccountId != null) {
      return const [OwnershipFilter.all];
    }
    return [
      OwnershipFilter.all,
      OwnershipFilter.primary,
      if (secondaryAccounts.isNotEmpty) OwnershipFilter.secondary,
      OwnershipFilter.notOwned,
    ];
  }

  /// Le compte de la restriction ([ownerFilterAccountId]), `null`
  /// sans restriction ou si ce compte n'existe plus. Donne son nom à la
  /// rubrique « Cartes de … » du panneau de filtres.
  Account? get ownerFilterAccount {
    final id = ownerFilterAccountId;
    if (id == null) return null;
    for (final account in accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  /// Vrai quand le choix « En plus du principal » / « Toutes ses
  /// cartes » a un sens : l'écran est restreint à un compte, et ce n'est
  /// pas le compte principal (qui n'a rien « en plus » de lui-même).
  bool get isOwnerCardsScopeAvailable {
    final id = ownerFilterAccountId;
    final primaryId = primaryAccountId;
    return id != null && primaryId != null && id != primaryId;
  }

  /// La portée réellement appliquée : [ownerCardsScope] quand le choix
  /// est proposé, sinon toutes les cartes du compte.
  OwnerCardsScope get effectiveOwnerCardsScope =>
      isOwnerCardsScopeAvailable ? ownerCardsScope : OwnerCardsScope.all;

  /// Le compte dont on peut séparer les cartes uniques des cartes
  /// partagées : celui de la restriction fixée à l'ouverture
  /// ([ownerFilterAccountId]), sinon le compte choisi dans le
  /// sous-filtre des secondaires. `null` quand aucun compte précis
  /// n'est suivi : le filtre de partage n'aurait alors pas de sens.
  String? get sharingFilterAccountId {
    final ownerId = ownerFilterAccountId;
    if (ownerId != null) return ownerId;
    if (ownershipFilter != OwnershipFilter.secondary) return null;
    return effectiveSecondaryFilterAccountId;
  }

  /// Vrai quand le filtre de partage a quelque chose à départager : un
  /// compte est suivi, et il existe au moins un autre compte.
  bool get isSharingFilterAvailable =>
      sharingFilterAccountId != null && accounts.length > 1;

  /// Le filtre de partage réellement appliqué. Retombe sur
  /// [SharingFilter.all] quand le compte suivi disparaît (ex: retour à
  /// "Tous les secondaires"), sans effacer le choix : il revient dès
  /// qu'un compte est à nouveau sélectionné, pour comparer les comptes
  /// un par un.
  SharingFilter get effectiveSharingFilter =>
      isSharingFilterAvailable ? sharingFilter : SharingFilter.all;

  /// Cartes possédées par au moins un autre compte que [accountId],
  /// principal ou secondaire (tous sets confondus).
  Set<String> _ownedByOthersThan(String accountId) {
    final result = <String>{};
    for (final entry in ownershipByAccountId.entries) {
      if (entry.key == accountId) continue;
      result.addAll(entry.value);
    }
    return result;
  }

  /// Cartes que [accountId] possède et qu'aucun autre compte, principal
  /// ou secondaire, ne possède (tous sets confondus, comme
  /// [ownershipByAccountId]).
  Set<String> uniqueCardIdsOf(String accountId) {
    final owned = ownershipByAccountId[accountId] ?? const <String>{};
    return owned.difference(_ownedByOthersThan(accountId));
  }

  /// Cartes que [accountId] possède et qu'au moins un autre compte a
  /// aussi. Complément de [uniqueCardIdsOf] parmi les cartes du compte.
  Set<String> sharedCardIdsOf(String accountId) {
    final owned = ownershipByAccountId[accountId] ?? const <String>{};
    return owned.intersection(_ownedByOthersThan(accountId));
  }

  /// Nombre de cartes uniques du compte suivi, affiché sur la puce
  /// "Uniques" même quand elle n'est pas sélectionnée (voir
  /// [_sharingCount]).
  int get uniqueCardCount => _sharingCount(uniqueCardIdsOf);

  /// Nombre de cartes partagées du compte suivi, pour la puce
  /// "Partagées" (voir [_sharingCount]).
  int get sharedCardCount => _sharingCount(sharedCardIdsOf);

  /// Nombre de cartes que la puce de partage afficherait si on la
  /// sélectionnait : les cartes [idsOf] du compte suivi, parmi celles
  /// que montrent déjà la restriction et sa portée, le filtre de
  /// possession et les filtres de booster, de rareté et de type. 0
  /// quand aucun compte n'est suivi.
  int _sharingCount(Set<String> Function(String accountId) idsOf) {
    final accountId = sharingFilterAccountId;
    if (accountId == null) return 0;
    final ids = idsOf(accountId);
    return _applyContentFilters(_filterByOwnership(_scopedCards))
        .where((card) => ids.contains(card.id))
        .length;
  }

  /// Cartes possédées par le compte principal — ce que le tap
  /// simple bascule.
  Set<String> get primaryOwnedCardIds {
    final id = primaryAccountId;
    return id == null ? const {} : (ownershipByAccountId[id] ?? const {});
  }

  /// Union des cartes possédées par au moins un compte secondaire,
  /// pour le badge de la grille — le détail par compte se lit dans
  /// [ownershipByAccountId] au moment d'ouvrir le popup de
  /// double-tap.
  Set<String> get secondaryOwnedCardIds {
    final result = <String>{};
    for (final account in secondaryAccounts) {
      result.addAll(ownershipByAccountId[account.id] ?? const {});
    }
    return result;
  }

  /// Cartes du set une fois appliquée la restriction à un compte
  /// ([ownerFilterAccountId]) et sa portée ([effectiveOwnerCardsScope] :
  /// seulement les cartes absentes du compte principal, ou toutes),
  /// avant tout autre filtre. Sans restriction, ce sont simplement
  /// toutes les cartes. Ne concerne que ce qui est affiché dans la
  /// grille : les compteurs de progression ([baseTotal],
  /// [baseOwned]...) restent calculés sur tout le set.
  List<PokemonCard> get _scopedCards {
    final id = ownerFilterAccountId;
    if (id == null) return cards;
    var owned = ownershipByAccountId[id] ?? const <String>{};
    if (effectiveOwnerCardsScope == OwnerCardsScope.extras) {
      owned = owned.difference(primaryOwnedCardIds);
    }
    return cards.where((card) => owned.contains(card.id)).toList();
  }

  /// [_scopedCards] une fois appliqués le filtre de possession
  /// ([_filterByOwnership]) puis, s'il est actif, le filtre de partage
  /// ([effectiveSharingFilter]).
  List<PokemonCard> get _ownershipScopedCards {
    final byOwnership = _filterByOwnership(_scopedCards);
    final accountId = sharingFilterAccountId;
    if (accountId == null) return byOwnership;
    final Set<String> ids;
    switch (effectiveSharingFilter) {
      case SharingFilter.all:
        return byOwnership;
      case SharingFilter.unique:
        ids = uniqueCardIdsOf(accountId);
      case SharingFilter.shared:
        ids = sharedCardIdsOf(accountId);
    }
    return byOwnership.where((card) => ids.contains(card.id)).toList();
  }

  /// [base] restreintes par le filtre de possession. Les trois valeurs
  /// autres que [OwnershipFilter.all] forment une partition, comme les
  /// trois états du badge de `CardGridItem` :
  /// - principal : possédée par le compte principal ;
  /// - secondaires : possédée par un secondaire (celui du sous-filtre,
  ///   le cas échéant) mais pas par le principal ;
  /// - manquantes : possédée par aucun compte.
  List<PokemonCard> _filterByOwnership(List<PokemonCard> base) {
    final primaryIds = primaryOwnedCardIds;
    switch (ownershipFilter) {
      case OwnershipFilter.all:
        return base;
      case OwnershipFilter.primary:
        return base.where((card) => primaryIds.contains(card.id)).toList();
      case OwnershipFilter.secondary:
        final accountId = effectiveSecondaryFilterAccountId;
        final secondaryIds = accountId == null
            ? secondaryOwnedCardIds
            : (ownershipByAccountId[accountId] ?? const <String>{});
        return base
            .where(
              (card) =>
                  secondaryIds.contains(card.id) &&
                  !primaryIds.contains(card.id),
            )
            .toList();
      case OwnershipFilter.notOwned:
        final secondaryIds = secondaryOwnedCardIds;
        return base
            .where(
              (card) =>
                  !primaryIds.contains(card.id) &&
                  !secondaryIds.contains(card.id),
            )
            .toList();
    }
  }

  /// Raretés effectivement présentes dans ce set pour le volet
  /// [group] de [CardGridPager][../widgets/card_grid_pager.dart], dans
  /// l'ordre croissant de rareté, pour peupler `RarityFilterBar` —
  /// un sous-ensemble des 10 paliers possibles
  /// ([CardRarity.allTiers]). [CardGroupFilter.all] donne toutes les
  /// raretés du set, sans restriction ; [CardGroupFilter.diamond] et
  /// [CardGroupFilter.nonDiamond] restreignent respectivement aux
  /// cartes de la "collection de base" et aux cartes "alternatives"
  /// (voir [CardRarity.isBase]) — pour que le filtre affiché ne
  /// propose jamais une puce sans effet sur le volet actif. Quand
  /// l'écran est restreint à un compte ou à un filtre de possession,
  /// seules les raretés des cartes concernées sont proposées.
  List<CardRarity> availableRaritiesForGroup(CardGroupFilter group) {
    final present = <CardRarity>{};
    for (final card in _ownershipScopedCards) {
      if (group == CardGroupFilter.diamond && !_isBase(card)) continue;
      if (group == CardGroupFilter.nonDiamond && !_isAlternative(card)) {
        continue;
      }
      final rarity = CardRarity.fromCode(card.rarity);
      if (rarity != null) present.add(rarity);
    }
    return CardRarity.allTiers.where(present.contains).toList();
  }

  /// Types effectivement présents parmi les cartes concernées par la
  /// restriction à un compte et le filtre de possession, dans l'ordre
  /// de [CardKind.values] (éléments puis Dresseurs), pour peupler
  /// `CardKindFilterBar`. Comme pour les raretés, une puce qui ne
  /// montrerait rien n'est pas proposée.
  List<CardKind> get availableKinds {
    final present = {
      for (final card in _ownershipScopedCards) CardKind.of(card),
    };
    return CardKind.values.where(present.contains).toList();
  }

  /// Nombre de filtres actifs (booster, rareté, possession, type),
  /// pour la pastille du bouton de filtre de la barre du haut. Chaque
  /// filtre compte pour un, quel que soit le nombre de puces cochées ;
  /// le sous-filtre par compte secondaire, le filtre de partage et, sur
  /// un écran restreint à un compte, la portée « Toutes ses cartes »
  /// font partie de la possession. « En plus du principal » est la
  /// valeur par défaut de cet écran : elle ne compte pas.
  int get activeFilterCount {
    var count = 0;
    if (selectedPack != null) count++;
    if (selectedRarities.isNotEmpty) count++;
    final ownerScopeChanged = isOwnerCardsScopeAvailable &&
        ownerCardsScope != OwnerCardsScope.extras;
    if (ownershipFilter != OwnershipFilter.all ||
        effectiveSharingFilter != SharingFilter.all ||
        ownerScopeChanged) {
      count++;
    }
    if (selectedKinds.isNotEmpty) count++;
    return count;
  }

  /// Cartes à afficher compte tenu des filtres courants (restriction
  /// à un compte et sa portée, possession, partage, booster, rareté et
  /// type, cumulatifs).
  List<PokemonCard> get visibleCards =>
      _applyContentFilters(_ownershipScopedCards);

  /// Vrai quand un filtre de booster, de rareté ou de type est actif :
  /// le compteur de la barre du haut ne porte alors que sur une partie
  /// du set (voir [_progressCards]).
  bool get hasContentFilters =>
      selectedPack != null ||
      selectedRarities.isNotEmpty ||
      selectedKinds.isNotEmpty;

  /// [source] restreintes par les filtres qui choisissent *quelles*
  /// cartes regarder (booster, rareté, type), par opposition à la
  /// possession et à la restriction à un compte, qui disent *à qui*
  /// elles sont.
  List<PokemonCard> _applyContentFilters(List<PokemonCard> source) {
    var result = source;
    final pack = selectedPack;
    if (pack != null) {
      result = result.where((card) => card.packs.contains(pack)).toList();
    }
    if (selectedRarities.isNotEmpty) {
      result = result.where((card) {
        final rarity = CardRarity.fromCode(card.rarity);
        return rarity != null && selectedRarities.contains(rarity);
      }).toList();
    }
    if (selectedKinds.isNotEmpty) {
      result = result
          .where((card) => selectedKinds.contains(CardKind.of(card)))
          .toList();
    }
    return result;
  }

  /// Cartes sur lesquelles porte le compteur de la barre du haut
  /// (`SetProgressSummary`) : tout le set, restreint par les filtres
  /// de booster, de rareté et de type ([_applyContentFilters]).
  ///
  /// Le filtre de possession et la restriction à un compte ne
  /// s'appliquent pas : ils trient par possession, et le compteur
  /// mesure justement la possession. Avec "Manquantes", il afficherait
  /// toujours 0, et avec "Principal", toujours 100 %.
  List<PokemonCard> get _progressCards => _applyContentFilters(cards);

  /// [visibleCards] restreintes au volet [group] de
  /// [CardGridPager][../widgets/card_grid_pager.dart] — le même
  /// partage losange / non-losange que [CardGridPager] applique en
  /// interne pour ses volets ([CardRarity.isBase]), mais exposé ici
  /// pour que le bouton "+" de [SetDetailPage][../view/set_detail_page.dart]
  /// sache exactement quelles cartes sont affichées à l'écran au
  /// moment de l'appui, volet par volet.
  List<PokemonCard> visibleCardsForGroup(CardGroupFilter group) {
    if (group == CardGroupFilter.diamond) {
      return visibleCards.where(_isBase).toList();
    }
    if (group == CardGroupFilter.nonDiamond) {
      return visibleCards.where(_isAlternative).toList();
    }
    return visibleCards;
  }

  /// Nombre de cartes de la "collection de base" (rareté losange)
  /// parmi [_progressCards], et combien le compte principal en
  /// possède — pour `SetProgressSummary`. Suit les filtres de booster,
  /// de rareté et de type, mais pas celui de possession.
  int get baseTotal => _progressCards.where(_isBase).length;

  int get baseOwned => _progressCards
      .where((c) => _isBase(c) && primaryOwnedCardIds.contains(c.id))
      .length;

  /// Symétrique de [baseTotal]/[baseOwned] pour les "cartes
  /// alternatives" (tout ce qui n'est pas losange : étoile, couronne,
  /// chromatique). Les cartes sans rareté connue (rares promos) ne
  /// comptent ni dans l'un ni dans l'autre.
  int get alternativeTotal => _progressCards.where(_isAlternative).length;

  int get alternativeOwned => _progressCards
      .where((c) => _isAlternative(c) && primaryOwnedCardIds.contains(c.id))
      .length;

  /// [baseOwned] plus les cartes losange possédées par au moins un
  /// compte secondaire mais pas par le principal — jamais les deux
  /// à la fois pour une même carte (pas de double-comptage), et
  /// jamais plus d'une fois même si plusieurs secondaires la
  /// possèdent. Ne dépasse donc jamais [baseTotal].
  int get baseOwnedAllAccounts {
    final secondaryOnly = secondaryOwnedCardIds.difference(primaryOwnedCardIds);
    final extra = _progressCards
        .where((c) => _isBase(c) && secondaryOnly.contains(c.id));
    return baseOwned + extra.length;
  }

  /// Symétrique de [baseOwnedAllAccounts] pour les cartes
  /// alternatives.
  int get alternativeOwnedAllAccounts {
    final secondaryOnly = secondaryOwnedCardIds.difference(primaryOwnedCardIds);
    final extra = _progressCards
        .where((c) => _isAlternative(c) && secondaryOnly.contains(c.id));
    return alternativeOwned + extra.length;
  }

  /// Coût en points de booster des cartes du volet [group] que
  /// personne ne possède encore, pour `PackPointCostBanner`.
  ///
  /// Porte sur les mêmes cartes que le compteur de la barre du haut
  /// ([_progressCards]) : suit les filtres de booster, de rareté et de
  /// type, mais pas le filtre de possession ni la restriction à un
  /// compte. Une carte possédée seulement par un compte secondaire
  /// n'est pas comptée : elle s'obtient par un échange entre comptes,
  /// pas dans la boutique.
  ///
  /// Ne sait pas si le set est une promo (absente de la boutique) :
  /// c'est l'écran qui masque alors le bandeau.
  PackPointCost missingPackPointCostForGroup(CardGroupFilter group) {
    final primaryIds = primaryOwnedCardIds;
    final secondaryIds = secondaryOwnedCardIds;
    final missing = _progressCards.where((card) {
      if (group == CardGroupFilter.diamond && !_isBase(card)) return false;
      if (group == CardGroupFilter.nonDiamond && !_isAlternative(card)) {
        return false;
      }
      return !primaryIds.contains(card.id) && !secondaryIds.contains(card.id);
    });
    return const PackPointCostCalculator().compute(missing);
  }

  static bool _isBase(PokemonCard card) => CardRarity.isBase(card.rarity);

  /// Tout ce qui n'est pas losange, sans rareté connue y compris —
  /// exclure les cartes sans rareté ici les faisait disparaître à
  /// la fois de [baseTotal] et d'[alternativeTotal] (c'était le bug
  /// des totaux à 0 sur "Promo B").
  static bool _isAlternative(PokemonCard card) => !_isBase(card);

  /// Ne préserve jamais l'ancien message d'erreur : toute
  /// transition qui ne le fournit pas explicitement le réinitialise,
  /// pour ne pas réafficher une erreur déjà résolue.
  SetDetailState copyWith({
    SetDetailStatus? status,
    List<PokemonCard>? cards,
    List<Account>? accounts,
    Map<String, Set<String>>? ownershipByAccountId,
    Object? selectedPack = _unset,
    Set<CardRarity>? selectedRarities,
    Set<CardKind>? selectedKinds,
    OwnershipFilter? ownershipFilter,
    Object? secondaryFilterAccountId = _unset,
    Object? ownerFilterAccountId = _unset,
    OwnerCardsScope? ownerCardsScope,
    SharingFilter? sharingFilter,
    String? errorMessage,
  }) {
    return SetDetailState(
      status: status ?? this.status,
      cards: cards ?? this.cards,
      accounts: accounts ?? this.accounts,
      ownershipByAccountId: ownershipByAccountId ?? this.ownershipByAccountId,
      selectedPack: identical(selectedPack, _unset)
          ? this.selectedPack
          : selectedPack as String?,
      selectedRarities: selectedRarities ?? this.selectedRarities,
      selectedKinds: selectedKinds ?? this.selectedKinds,
      ownershipFilter: ownershipFilter ?? this.ownershipFilter,
      secondaryFilterAccountId: identical(secondaryFilterAccountId, _unset)
          ? this.secondaryFilterAccountId
          : secondaryFilterAccountId as String?,
      ownerFilterAccountId: identical(ownerFilterAccountId, _unset)
          ? this.ownerFilterAccountId
          : ownerFilterAccountId as String?,
      ownerCardsScope: ownerCardsScope ?? this.ownerCardsScope,
      sharingFilter: sharingFilter ?? this.sharingFilter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        cards,
        accounts,
        ownershipByAccountId,
        selectedPack,
        selectedRarities,
        selectedKinds,
        ownershipFilter,
        secondaryFilterAccountId,
        ownerFilterAccountId,
        ownerCardsScope,
        sharingFilter,
        errorMessage,
      ];
}