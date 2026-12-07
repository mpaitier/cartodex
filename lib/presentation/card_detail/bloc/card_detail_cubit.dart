import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/card_account_ownership.dart';
import '../../../domain/usecases/get_card_ownership.dart';
import '../../../domain/usecases/set_card_owned.dart';
import 'card_detail_state.dart';

/// ViewModel de l'écran de détail d'une carte : charge, pour chaque
/// compte, s'il possède la carte, et bascule cette possession quand
/// on touche un compte.
///
/// Le basculement est optimiste, comme dans la grille d'un set : la
/// ligne change tout de suite, avant l'écriture en base. Si l'écriture
/// échoue, la ligne revient en arrière et un message d'erreur est
/// exposé. Les lignes gardent leur place : le tri par possession
/// (voir `GetCardOwnership`) n'est fait qu'au chargement, pour qu'un
/// compte ne saute pas sous le doigt au moment du tap.
///
/// La grille du set relit la possession de la carte au retour (voir
/// `CardOwnershipReloaded`). Enregistré en `registerFactory`, une
/// instance par écran.
class CardDetailCubit extends Cubit<CardDetailState> {
  CardDetailCubit({
    required GetCardOwnership getCardOwnership,
    required SetCardOwned setCardOwned,
  })  : _getCardOwnership = getCardOwnership,
        _setCardOwned = setCardOwned,
        super(const CardDetailState());

  final GetCardOwnership _getCardOwnership;
  final SetCardOwned _setCardOwned;

  /// Carte affichée, connue après le premier [load].
  String? _cardId;

  /// Lit la possession de la carte [cardId] par chaque compte. Sert
  /// aussi au bouton « Réessayer » après un échec.
  Future<void> load(String cardId) async {
    _cardId = cardId;
    emit(const CardDetailState(status: CardDetailStatus.loading));
    final result = await _getCardOwnership(
      GetCardOwnershipParams(cardId: cardId),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        CardDetailState(
          status: CardDetailStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (ownerships) => emit(
        CardDetailState(
          status: CardDetailStatus.loaded,
          ownerships: ownerships,
        ),
      ),
    );
  }

  /// Bascule la possession de la carte pour le compte [accountId].
  /// Sans effet tant que la possession n'est pas chargée, ou pour un
  /// compte absent de la liste.
  Future<void> toggle(String accountId) async {
    final cardId = _cardId;
    if (cardId == null || state.status != CardDetailStatus.loaded) return;
    final index = state.ownerships.indexWhere(
      (ownership) => ownership.account.id == accountId,
    );
    if (index < 0) return;

    final current = state.ownerships[index];
    final owned = !current.ownsCard;
    emit(
      state.copyWith(
        ownerships: _replaceAt(
          index,
          CardAccountOwnership(account: current.account, ownsCard: owned),
        ),
      ),
    );

    final result = await _setCardOwned(
      SetCardOwnedParams(cardId: cardId, accountId: accountId, owned: owned),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          ownerships: _replaceAt(index, current),
          errorMessage: failure.message,
        ),
      ),
      (_) {},
    );
  }

  /// Copie de la liste courante avec [ownership] à la place [index].
  List<CardAccountOwnership> _replaceAt(
    int index,
    CardAccountOwnership ownership,
  ) {
    return List<CardAccountOwnership>.from(state.ownerships)
      ..[index] = ownership;
  }
}
