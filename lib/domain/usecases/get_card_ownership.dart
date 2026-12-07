import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/error/failures.dart';
import '../entities/account.dart';
import '../entities/card_account_ownership.dart';
import '../repositories/account_repository.dart';
import '../repositories/card_repository.dart';
import '../usecase.dart';

/// Indique, pour chaque compte suivi, s'il possède la carte
/// [GetCardOwnershipParams.cardId].
///
/// Tous les comptes figurent dans la liste, même ceux qui n'ont pas la
/// carte. Ordre d'affichage : le compte principal toujours en premier,
/// qu'il ait la carte ou non, puis les secondaires qui la possèdent,
/// puis ceux qui ne l'ont pas. Dans chaque groupe, l'ordre renvoyé par
/// le dépôt (ordre de création) est conservé. Sans aucun compte, la
/// liste est vide.
///
/// Lecture seule, uniquement depuis la base locale : utilisé par
/// l'écran de détail d'une carte (`CardDetailCubit`).
class GetCardOwnership
    implements UseCase<List<CardAccountOwnership>, GetCardOwnershipParams> {
  const GetCardOwnership({
    required CardRepository cardRepository,
    required AccountRepository accountRepository,
  })  : _cardRepository = cardRepository,
        _accountRepository = accountRepository;

  final CardRepository _cardRepository;
  final AccountRepository _accountRepository;

  @override
  Future<Either<Failure, List<CardAccountOwnership>>> call(
    GetCardOwnershipParams params,
  ) async {
    final accountsResult = await _accountRepository.getAccounts();
    final accountsFailure = accountsResult.fold((f) => f, (_) => null);
    if (accountsFailure != null) return Left(accountsFailure);
    final accounts = accountsResult.getOrElse(() => const <Account>[]);

    final ownerships = <CardAccountOwnership>[];
    for (final account in accounts) {
      final ownedResult = await _cardRepository.getOwnedCardIds(account.id);
      final ownedFailure = ownedResult.fold((f) => f, (_) => null);
      if (ownedFailure != null) return Left(ownedFailure);
      final ownedIds = ownedResult.getOrElse(() => const <String>{});
      ownerships.add(
        CardAccountOwnership(
          account: account,
          ownsCard: ownedIds.contains(params.cardId),
        ),
      );
    }
    return Right(_sorted(ownerships));
  }

  /// [ownerships] dans l'ordre d'affichage : principal, puis
  /// secondaires qui ont la carte, puis les autres. `where` garde
  /// l'ordre d'origine dans chaque groupe.
  List<CardAccountOwnership> _sorted(List<CardAccountOwnership> ownerships) {
    bool isSecondary(CardAccountOwnership o) => !o.account.isPrimary;
    return [
      ...ownerships.where((o) => o.account.isPrimary),
      ...ownerships.where((o) => isSecondary(o) && o.ownsCard),
      ...ownerships.where((o) => isSecondary(o) && !o.ownsCard),
    ];
  }
}

/// Paramètres attendus par [GetCardOwnership].
class GetCardOwnershipParams extends Equatable {
  const GetCardOwnershipParams({required this.cardId});

  /// Identifiant de la carte (ex: "A1-1", voir `PokemonCard.id`).
  final String cardId;

  @override
  List<Object?> get props => [cardId];
}
