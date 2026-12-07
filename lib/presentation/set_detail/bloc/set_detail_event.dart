import 'package:equatable/equatable.dart';

import '../../../core/constants/card_rarities.dart';
import '../../../domain/entities/card_kind.dart';
import 'owner_cards_scope.dart';
import 'ownership_filter.dart';
import 'sharing_filter.dart';

/// Événements gérés par [SetDetailBloc][set_detail_bloc.dart].
abstract class SetDetailEvent extends Equatable {
  const SetDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Déclenché à l'ouverture de l'écran : charge les cartes du set
/// [setId] et l'ensemble des identifiants de cartes possédées.
///
/// [ownerFilterAccountId], quand fourni, restreint l'affichage aux
/// cartes de ce compte (utilisé depuis le profil d'un compte
/// secondaire) : par défaut, seulement celles que le compte principal
/// n'a pas (voir `OwnerCardsScope`). `null` = aucune restriction.
///
/// [sharingFilter] sélectionne d'emblée un filtre de partage (ouverture
/// depuis le profil d'un compte en mode cartes uniques).
class SetDetailStarted extends SetDetailEvent {
  const SetDetailStarted(
    this.setId, {
    this.ownerFilterAccountId,
    this.sharingFilter = SharingFilter.all,
  });

  final String setId;
  final String? ownerFilterAccountId;
  final SharingFilter sharingFilter;

  @override
  List<Object?> get props => [setId, ownerFilterAccountId, sharingFilter];
}

/// Déclenché par un appui simple sur une carte : bascule sa
/// possession pour le compte principal.
class CardOwnershipToggled extends SetDetailEvent {
  const CardOwnershipToggled(this.cardId);

  final String cardId;

  @override
  List<Object?> get props => [cardId];
}

/// Déclenché par la sélection d'un compte dans le popup ouvert au
/// double-tap : bascule la possession de la carte pour ce compte
/// secondaire précis.
class SecondaryOwnershipToggled extends SetDetailEvent {
  const SecondaryOwnershipToggled({
    required this.cardId,
    required this.accountId,
  });

  final String cardId;
  final String accountId;

  @override
  List<Object?> get props => [cardId, accountId];
}

/// Déclenché au retour du détail d'une carte (`CardDetailPage`), où
/// la possession de [cardId] a pu changer pour n'importe quel compte :
/// relit cette possession en base pour mettre la grille à jour.
class CardOwnershipReloaded extends SetDetailEvent {
  const CardOwnershipReloaded(this.cardId);

  final String cardId;

  @override
  List<Object?> get props => [cardId];
}

/// Déclenché par le bouton "+" de l'écran (après confirmation) :
/// marque toutes les cartes de [cardIds] comme possédées par le
/// compte principal, en une seule fois. [cardIds] dépend du volet
/// actif de [CardGridPager][../widgets/card_grid_pager.dart] au
/// moment de l'appui — voir `SetDetailState.visibleCardsForGroup`.
class BulkCardsMarkedOwned extends SetDetailEvent {
  const BulkCardsMarkedOwned(this.cardIds);

  final List<String> cardIds;

  @override
  List<Object?> get props => [cardIds];
}

/// Déclenché par la sélection d'un booster dans le filtre.
/// `null` signifie "tous les boosters".
class PackFilterChanged extends SetDetailEvent {
  const PackFilterChanged(this.pack);

  final String? pack;

  @override
  List<Object?> get props => [pack];
}

/// Déclenché par un changement dans le filtre de rareté (multi-
/// sélection). Un ensemble vide signifie "toutes les raretés".
class RarityFilterChanged extends SetDetailEvent {
  const RarityFilterChanged(this.rarities);

  final Set<CardRarity> rarities;

  @override
  List<Object?> get props => [rarities];
}

/// Déclenché par un changement dans le filtre par type (multi-
/// sélection d'éléments de Pokémon et de types de Dresseur, voir
/// [CardKind]). Un ensemble vide signifie "tous les types".
class KindFilterChanged extends SetDetailEvent {
  const KindFilterChanged(this.kinds);

  final Set<CardKind> kinds;

  @override
  List<Object?> get props => [kinds];
}

/// Déclenché par le bouton "Réinitialiser" du panneau de filtres :
/// remet booster, rareté, possession (sous-filtre, partage et portée
/// « En plus du principal » compris) et type à leur valeur par défaut.
/// Ne touche pas à la restriction à un compte fixée à l'ouverture de
/// l'écran.
class FiltersCleared extends SetDetailEvent {
  const FiltersCleared();
}

/// Déclenché par la sélection d'une puce dans
/// [OwnershipFilterBar][../widgets/ownership_filter_bar.dart].
/// Remet à zéro le sous-filtre par compte secondaire.
class OwnershipFilterChanged extends SetDetailEvent {
  const OwnershipFilterChanged(this.filter);

  final OwnershipFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// Déclenché par la sélection d'une puce dans
/// [SecondaryAccountFilterBar][../widgets/secondary_account_filter_bar.dart],
/// visible seulement quand le filtre "secondaires" est actif. `null`
/// signifie "tous les secondaires".
class SecondaryAccountFilterChanged extends SetDetailEvent {
  const SecondaryAccountFilterChanged(this.accountId);

  final String? accountId;

  @override
  List<Object?> get props => [accountId];
}

/// Déclenché par [SharingFilterBar][../widgets/sharing_filter_bar.dart] :
/// toutes les cartes du compte suivi, seulement celles qu'il est le
/// seul à posséder, ou seulement celles qu'un autre compte a aussi
/// (voir `SetDetailState.sharingFilterAccountId`).
class SharingFilterChanged extends SetDetailEvent {
  const SharingFilterChanged(this.filter);

  final SharingFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// Déclenché par [OwnerCardsScopeBar][../widgets/owner_cards_scope_bar.dart],
/// sur un écran restreint à un compte secondaire : seulement les cartes
/// que ce compte a en plus du principal, ou toutes ses cartes.
class OwnerCardsScopeChanged extends SetDetailEvent {
  const OwnerCardsScopeChanged(this.scope);

  final OwnerCardsScope scope;

  @override
  List<Object?> get props => [scope];
}
