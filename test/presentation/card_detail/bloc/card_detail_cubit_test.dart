import 'package:cartodex/core/error/failures.dart';
import 'package:cartodex/domain/usecases/get_card_ownership.dart';
import 'package:cartodex/presentation/card_detail/bloc/card_detail_cubit.dart';
import 'package:cartodex/presentation/card_detail/bloc/card_detail_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_repositories.dart';

CardDetailCubit _cubit({
  FakeCardRepository? cardRepository,
  FakeAccountRepository? accountRepository,
}) =>
    CardDetailCubit(
      getCardOwnership: GetCardOwnership(
        cardRepository: cardRepository ?? FakeCardRepository(),
        accountRepository: accountRepository ?? FakeAccountRepository(),
      ),
    );

void main() {
  group('CardDetailCubit', () {
    test('démarre en chargement, sans possession', () {
      final cubit = _cubit();
      addTearDown(cubit.close);
      expect(cubit.state.status, CardDetailStatus.initial);
      expect(cubit.state.isLoading, isTrue);
      expect(cubit.state.ownerships, isEmpty);
    });

    test('load lit la possession et compte les comptes qui ont la carte',
        () async {
      final cubit = _cubit(
        cardRepository: FakeCardRepository(
          ownedByAccountId: {
            'main': {'A1-1'},
            'second': {'A1-1'},
          },
        ),
        accountRepository: FakeAccountRepository(
          accounts: [
            testAccount('main', isPrimary: true),
            testAccount('second'),
            testAccount('third'),
          ],
        ),
      );
      addTearDown(cubit.close);

      await cubit.load('A1-1');

      expect(cubit.state.status, CardDetailStatus.loaded);
      expect(cubit.state.ownerships, hasLength(3));
      expect(cubit.state.ownerCount, 2);
    });

    test('load en échec garde le message d’erreur', () async {
      final cubit = _cubit(
        accountRepository: FakeAccountRepository(
          failure: const CacheFailure('comptes illisibles'),
        ),
      );
      addTearDown(cubit.close);

      await cubit.load('A1-1');

      expect(cubit.state.status, CardDetailStatus.failure);
      expect(cubit.state.errorMessage, 'comptes illisibles');
      expect(cubit.state.ownerships, isEmpty);
    });
  });
}
