import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/card_rarities.dart';
import '../../../domain/usecase.dart';
import '../../../domain/usecases/get_accounts.dart';
import '../../../domain/usecases/get_cards_by_set.dart';
import '../../../domain/usecases/get_owned_cards_id.dart';
import '../../../domain/usecases/set_card_owned.dart';
import 'owner_cards_scope.dart';
import 'ownership_filter.dart';
import 'set_detail_event.dart';
import 'set_detail_state.dart';
import 'sharing_filter.dart';

/// ViewModel de l'écran de détail d'un set.
///
/// La possession est par compte : ce Bloc charge, à l'ouverture de
/// l'écran, tous les comptes existants et ce que chacun possède
/// dans ce set. Le tap simple bascule toujours la possession pour
/// le compte principal ; le double-tap ouvre un popup pour choisir
/// un compte secondaire précis (voir
/// [SecondaryAccountPickerDialog][../widgets/secondary_account_picker_dialog.dart]) ;
/// le bouton "+" (après confirmation) en bascule plusieurs à la fois
/// pour le compte principal (voir [BulkCardsMarkedOwned]). Au retour
/// du détail d'une carte, où chaque compte peut être coché ou
/// décoché, [CardOwnershipReloaded] relit la possession de cette
/// carte.
///
/// L'écran peut être ouvert restreint aux cartes d'un compte (voir
/// `SetDetailStarted.ownerFilterAccountId`) : la restriction est
/// mémorisée dans l'état à l'ouverture, et appliquée par
/// `SetDetailState.visibleCards`, par défaut aux seules cartes que le
/// compte principal n'a pas (voir [OwnerCardsScopeChanged]).
///
/// Les filtres (booster, rareté, possession avec son sous-filtre par
/// compte secondaire et son filtre de partage) vivent dans l'état et
/// sont appliqués par
/// `SetDetailState.visibleCards`. Un changement de filtre de
/// possession retire de la sélection de rareté les puces qui ne
/// correspondent plus à aucune carte, sans quoi la grille se viderait
/// sans qu'aucune puce cochée ne l'explique.
///
/// La possession se met à jour de façon optimiste, quel que soit
/// le compte visé : l'UI change immédiatement, avant même la
/// réponse du use case. En cas d'échec de la persistance locale,
/// l'état revient en arrière et un message d'erreur est exposé — la
/// vue l'affiche en SnackBar plutôt que de remplacer toute la
/// grille.
class SetDetailBloc extends Bloc<SetDetailEvent, SetDetailState> {
  SetDetailBloc({
    required GetCardsBySet getCardsBySet,
    required GetOwnedCardIds getOwnedCardIds,
    required SetCardOwned setCardOwned,
    required GetAccounts getAccounts,
  })  : _getCardsBySet = getCardsBySet,
        _getOwnedCardIds = getOwnedCardIds,
        _setCardOwned = setCardOwned,
        _getAccounts = getAccounts,
        super(const SetDetailState()) {
    on<SetDetailStarted>(_onStarted);
    on<CardOwnershipToggled>(_onCardOwnershipToggled);
    on<SecondaryOwnershipToggled>(_onSecondaryOwnershipToggled);
    on<CardOwnershipReloaded>(_onCardOwnershipReloaded);
    on<BulkCardsMarkedOwned>(_onBulkCardsMarkedOwned);
    on<PackFilterChanged>(_onPackFilterChanged);
    on<RarityFilterChanged>(_onRarityFilterChanged);
    on<KindFilterChanged>(_onKindFilterChanged);
    on<FiltersCleared>(_onFiltersCleared);
    on<OwnershipFilterChanged>(_onOwnershipFilterChanged);
    on<SecondaryAccountFilterChanged>(_onSecondaryAccountFilterChanged);
    on<SharingFilterChanged>(_onSharingFilterChanged);
    on<OwnerCardsScopeChanged>(_onOwnerCardsScopeChanged);
  }

  final GetCardsBySet _getCardsBySet;
  final GetOwnedCardIds _getOwnedCardIds;
  final SetCardOwned _setCardOwned;
  final GetAccounts _getAccounts;

  Future<void> _onStarted(
    SetDetailStarted event,
    Emitter<SetDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        status: SetDetailStatus.loading,
        ownerFilterAccountId: event.ownerFilterAccountId,
        ownerCardsScope: OwnerCardsScope.extras,
        sharingFilter: event.sharingFilter,
      ),
    );

    final cardsResult =
        await _getCardsBySet(GetCardsBySetParams(setId: event.setId));
    final accountsResult = await _getAccounts(const NoParams());

    final failure = cardsResult.fold((f) => f, (_) => null) ??
        accountsResult.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(
        state.copyWith(
          status: SetDetailStatus.error,
          errorMessage: failure.message,
        ),
      );
      return;
    }

    final cards = cardsResult.getOrElse(() => const []);
    final accounts = accountsResult.getOrElse(() => const []);

    // La possession de chaque compte est lue séparément : peu de
    // comptes en pratique, et ça garde le use case simple (un seul
    // compte à la fois, réutilisé tel quel pour le tap comme pour
    // le double-tap plus bas).
    final ownershipByAccountId = <String, Set<String>>{};
    for (final account in accounts) {
      final ownedResult = await _getOwnedCardIds(
        GetOwnedCardIdsParams(accountId: account.id),
      );
      final ownedFailure = ownedResult.fold((f) => f, (_) => null);
      if (ownedFailure != null) {
        emit(
          state.copyWith(
            status: SetDetailStatus.error,
            errorMessage: ownedFailure.message,
          ),
        );
        return;
      }
      ownershipByAccountId[account.id] =
          ownedResult.getOrElse(() => const <String>{});
    }

    emit(
      state.copyWith(
        status: SetDetailStatus.loaded,
        cards: cards,
        accounts: accounts,
        ownershipByAccountId: ownershipByAccountId,
      ),
    );
  }

  Future<void> _onCardOwnershipToggled(
    CardOwnershipToggled event,
    Emitter<SetDetailState> emit,
  ) async {
    final accountId = state.primaryAccountId;
    if (accountId == null) {
      emit(
        state.copyWith(
          errorMessage:
              'Crée un compte avant de marquer des cartes comme possédées.',
        ),
      );
      return;
    }
    await _toggleOwnershipForAccount(accountId, event.cardId, emit);
  }

  Future<void> _onSecondaryOwnershipToggled(
    SecondaryOwnershipToggled event,
    Emitter<SetDetailState> emit,
  ) async {
    await _toggleOwnershipForAccount(event.accountId, event.cardId, emit);
  }

  Future<void> _toggleOwnershipForAccount(
    String accountId,
    String cardId,
    Emitter<SetDetailState> emit,
  ) async {
    final previousMap = state.ownershipByAccountId;
    final currentIds = previousMap[accountId] ?? const <String>{};
    final wasOwned = currentIds.contains(cardId);
    final optimisticIds = Set<String>.from(currentIds);
    if (wasOwned) {
      optimisticIds.remove(cardId);
    } else {
      optimisticIds.add(cardId);
    }
    final optimisticMap = Map<String, Set<String>>.from(previousMap)
      ..[accountId] = optimisticIds;
    emit(state.copyWith(ownershipByAccountId: optimisticMap));

    final result = await _setCardOwned(
      SetCardOwnedParams(
        cardId: cardId,
        accountId: accountId,
        owned: !wasOwned,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          ownershipByAccountId: previousMap,
          errorMessage: failure.message,
        ),
      ),
      (_) {},
    );
  }

  /// Relit en base, pour chaque compte, s'il possède [event.cardId],
  /// et met à jour cette seule carte dans l'état. Pas de mise à jour
  /// optimiste ici : l'écriture a déjà eu lieu dans le détail de la
  /// carte. Sans changement, l'état reste égal au précédent et la
  /// grille ne se reconstruit pas.
  Future<void> _onCardOwnershipReloaded(
    CardOwnershipReloaded event,
    Emitter<SetDetailState> emit,
  ) async {
    if (state.status != SetDetailStatus.loaded) return;

    final refreshedMap =
        Map<String, Set<String>>.from(state.ownershipByAccountId);
    for (final account in state.accounts) {
      final ownedResult = await _getOwnedCardIds(
        GetOwnedCardIdsParams(accountId: account.id),
      );
      final ownedFailure = ownedResult.fold((f) => f, (_) => null);
      if (ownedFailure != null) {
        emit(state.copyWith(errorMessage: ownedFailure.message));
        return;
      }
      final ownsCard = ownedResult
          .getOrElse(() => const <String>{})
          .contains(event.cardId);
      final ids = Set<String>.from(
        refreshedMap[account.id] ?? const <String>{},
      );
      if (ownsCard) {
        ids.add(event.cardId);
      } else {
        ids.remove(event.cardId);
      }
      refreshedMap[account.id] = ids;
    }
    emit(state.copyWith(ownershipByAccountId: refreshedMap));
  }

  /// Marque [event.cardIds] comme possédées par le compte principal,
  /// en une fois. Tout ou rien : au premier échec, l'état entier
  /// revient à ce qu'il était avant l'appui sur "+" — plus simple à
  /// comprendre pour l'utilisateur qu'un ajout partiel silencieux.
  /// Ne touche pas aux identifiants déjà possédés (pas d'écriture
  /// inutile en base).
  Future<void> _onBulkCardsMarkedOwned(
    BulkCardsMarkedOwned event,
    Emitter<SetDetailState> emit,
  ) async {
    final accountId = state.primaryAccountId;
    if (accountId == null) {
      emit(
        state.copyWith(
          errorMessage:
              'Crée un compte avant de marquer des cartes comme possédées.',
        ),
      );
      return;
    }

    final previousMap = state.ownershipByAccountId;
    final currentIds = previousMap[accountId] ?? const <String>{};
    final idsToAdd =
        event.cardIds.where((id) => !currentIds.contains(id)).toList();
    if (idsToAdd.isEmpty) return;

    final optimisticMap = Map<String, Set<String>>.from(previousMap)
      ..[accountId] = {...currentIds, ...idsToAdd};
    emit(state.copyWith(ownershipByAccountId: optimisticMap));

    for (final cardId in idsToAdd) {
      final result = await _setCardOwned(
        SetCardOwnedParams(cardId: cardId, accountId: accountId, owned: true),
      );
      final failure = result.fold((f) => f, (_) => null);
      if (failure != null) {
        emit(
          state.copyWith(
            ownershipByAccountId: previousMap,
            errorMessage: failure.message,
          ),
        );
        return;
      }
    }
  }

  Future<void> _onPackFilterChanged(
    PackFilterChanged event,
    Emitter<SetDetailState> emit,
  ) async {
    emit(state.copyWith(selectedPack: event.pack));
  }

  Future<void> _onRarityFilterChanged(
    RarityFilterChanged event,
    Emitter<SetDetailState> emit,
  ) async {
    emit(state.copyWith(selectedRarities: event.rarities));
  }

  Future<void> _onKindFilterChanged(
    KindFilterChanged event,
    Emitter<SetDetailState> emit,
  ) async {
    emit(state.copyWith(selectedKinds: event.kinds));
  }

  Future<void> _onFiltersCleared(
    FiltersCleared event,
    Emitter<SetDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedPack: null,
        selectedRarities: const {},
        selectedKinds: const {},
        ownershipFilter: OwnershipFilter.all,
        secondaryFilterAccountId: null,
        ownerCardsScope: OwnerCardsScope.extras,
        sharingFilter: SharingFilter.all,
      ),
    );
  }

  /// Change le filtre de possession et remet le sous-filtre par
  /// compte à "tous" et le filtre de partage à "toutes" : un compte
  /// choisi pour un filtre n'a pas de sens pour un autre. Sur un écran
  /// restreint à un compte, le filtre de partage ne dépend pas du
  /// filtre de possession (qui n'y est pas proposé) : il est conservé.
  Future<void> _onOwnershipFilterChanged(
    OwnershipFilterChanged event,
    Emitter<SetDetailState> emit,
  ) async {
    final next = state.copyWith(
      ownershipFilter: event.filter,
      secondaryFilterAccountId: null,
      sharingFilter: state.ownerFilterAccountId != null
          ? state.sharingFilter
          : SharingFilter.all,
    );
    emit(_withValidFilters(next));
  }

  Future<void> _onSecondaryAccountFilterChanged(
    SecondaryAccountFilterChanged event,
    Emitter<SetDetailState> emit,
  ) async {
    final next = state.copyWith(secondaryFilterAccountId: event.accountId);
    emit(_withValidFilters(next));
  }

  /// Change le filtre de partage. Le choix est conservé quand on passe
  /// d'un compte secondaire à l'autre dans le sous-filtre : on compare
  /// ainsi les cartes uniques (ou partagées) des comptes un par un.
  Future<void> _onSharingFilterChanged(
    SharingFilterChanged event,
    Emitter<SetDetailState> emit,
  ) async {
    emit(_withValidFilters(state.copyWith(sharingFilter: event.filter)));
  }

  /// Passe de « En plus du principal » à « Toutes ses cartes », ou
  /// l'inverse. Les filtres de partage, de rareté et de type restent
  /// en place, épurés des puces qui ne correspondent plus à aucune
  /// carte.
  Future<void> _onOwnerCardsScopeChanged(
    OwnerCardsScopeChanged event,
    Emitter<SetDetailState> emit,
  ) async {
    emit(_withValidFilters(state.copyWith(ownerCardsScope: event.scope)));
  }

  /// Retire de [next] les raretés et les types cochés qui ne
  /// correspondent plus à aucune carte après un changement de filtre
  /// de possession, sans quoi la grille se viderait sans qu'aucune
  /// puce visible ne l'explique (idem après un changement du filtre de
  /// partage ou de la portée d'un écran restreint à un compte). Pour les raretés, on compare au volet
  /// "tout" : une rareté cochée l'a été sur un volet où elle était
  /// proposée, donc présente dans le volet "tout" exactement quand
  /// elle l'est dans son propre volet.
  SetDetailState _withValidFilters(SetDetailState next) {
    final availableRarities =
        next.availableRaritiesForGroup(CardGroupFilter.all).toSet();
    final keptRarities =
        next.selectedRarities.where(availableRarities.contains).toSet();
    final availableKinds = next.availableKinds.toSet();
    final keptKinds =
        next.selectedKinds.where(availableKinds.contains).toSet();
    if (keptRarities.length == next.selectedRarities.length &&
        keptKinds.length == next.selectedKinds.length) {
      return next;
    }
    return next.copyWith(
      selectedRarities: keptRarities,
      selectedKinds: keptKinds,
    );
  }
}