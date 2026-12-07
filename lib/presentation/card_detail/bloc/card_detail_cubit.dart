import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/get_card_ownership.dart';
import 'card_detail_state.dart';

/// ViewModel de l'écran de détail d'une carte : charge, pour chaque
/// compte, s'il possède la carte.
///
/// Lecture seule : la possession se modifie toujours depuis la grille
/// du set (tap, double-tap). L'écran est rouvert à chaque appui long,
/// donc relu à chaque fois : pas besoin de suivre les changements
/// faits ailleurs. Enregistré en `registerFactory`, une instance par
/// écran.
class CardDetailCubit extends Cubit<CardDetailState> {
  CardDetailCubit({required GetCardOwnership getCardOwnership})
      : _getCardOwnership = getCardOwnership,
        super(const CardDetailState());

  final GetCardOwnership _getCardOwnership;

  /// Lit la possession de la carte [cardId] par chaque compte. Sert
  /// aussi au bouton « Réessayer » après un échec.
  Future<void> load(String cardId) async {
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
}
