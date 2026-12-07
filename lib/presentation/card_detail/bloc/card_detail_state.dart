import 'package:equatable/equatable.dart';

import '../../../domain/entities/card_account_ownership.dart';

/// Étape du chargement de [CardDetailState].
enum CardDetailStatus {
  initial,
  loading,

  /// Possession lue, détaillée dans [CardDetailState.ownerships].
  loaded,

  /// Échec de la lecture, détaillé dans [CardDetailState.errorMessage].
  failure,
}

/// État de l'écran de détail d'une carte — voir
/// [CardDetailCubit][card_detail_cubit.dart].
///
/// La carte et son set ne sont pas dans l'état : ils sont passés tels
/// quels à l'écran, déjà connus de la grille. Seule la possession par
/// compte est chargée.
class CardDetailState extends Equatable {
  const CardDetailState({
    this.status = CardDetailStatus.initial,
    this.ownerships = const [],
    this.errorMessage,
  });

  final CardDetailStatus status;

  /// Un élément par compte, principal en tête.
  final List<CardAccountOwnership> ownerships;

  final String? errorMessage;

  bool get isLoading =>
      status == CardDetailStatus.initial || status == CardDetailStatus.loading;

  /// Nombre de comptes qui possèdent la carte.
  int get ownerCount =>
      ownerships.where((ownership) => ownership.ownsCard).length;

  @override
  List<Object?> get props => [status, ownerships, errorMessage];
}
