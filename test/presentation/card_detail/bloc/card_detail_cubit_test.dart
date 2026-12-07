import 'package:cartodex/core/error/failures.dart';
import 'package:cartodex/domain/usecases/get_card_ownership.dart';
import 'package:cartodex/domain/usecases/set_card_owned.dart';
import 'package:cartodex/presentation/card_detail/bloc/card_detail_cubit.dart';
import 'package:cartodex/presentation/card_detail/bloc/card_detail_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_repositories.dart';

CardDetailCubit _cubit({
  FakeCardRepository? cardRepository,
  FakeAccountRepository? accountRepository,
}) {
  final cards = cardRepository ?? FakeCardRepository();
  return CardDetailCubit(
    getCardOwnership: GetCardOwnership(
      cardRepository: cards,
      accountRepository: accountRepository ?? FakeAccountRepository(),
    ),
    setCardOwned: SetCardOwned(cards),
  );
}

FakeAccountRepository _threeAccounts() => FakeAccountRepository(
      accounts: [
        testAccount('main', isPrimary: true),
        testAccount('second'),
        testAccount('third'),
      ],
    );

/// Possession affichée, compte par compte, dans l'ordre de la liste.
Map<String, bool> _shown(CardDetailCubit cubit) => {
      for (final ownership in cubit.state.ownerships)
        ownership.account.id: ownership.ownsCard,
    };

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
        accountRepository: _threeAccounts(),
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

    test('toggle coche puis décoche la carte pour un compte, en base aussi',
        () async {
      final cards = FakeCardRepository();
      final cubit = _cubit(
        cardRepository: cards,
        accountRepository: _threeAccounts(),
      );
      addTearDown(cubit.close);
      await cubit.load('A1-1');

      await cubit.toggle('second');

      expect(_shown(cubit)['second'], isTrue);
      expect(cubit.state.ownerCount, 1);
      expect(cards.ownedByAccountId['second'], contains('A1-1'));

      await cubit.toggle('second');

      expect(_shown(cubit)['second'], isFalse);
      expect(cards.ownedByAccountId['second'], isNot(contains('A1-1')));
    });

    test('toggle garde la place des comptes dans la liste', () async {
      final cubit = _cubit(accountRepository: _threeAccounts());
      addTearDown(cubit.close);
      await cubit.load('A1-1');
      final orderBefore = _shown(cubit).keys.toList();

      await cubit.toggle('third');

      expect(_shown(cubit).keys.toList(), orderBefore);
    });

    test('toggle en échec revient en arrière avec un message', () async {
      final cubit = _cubit(
        cardRepository: FakeCardRepository()..failWrites = true,
        accountRepository: _threeAccounts(),
      );
      addTearDown(cubit.close);
      await cubit.load('A1-1');

      await cubit.toggle('main');

      expect(cubit.state.status, CardDetailStatus.loaded);
      expect(_shown(cubit)['main'], isFalse);
      expect(cubit.state.errorMessage, 'écriture impossible');
    });

    test('toggle avant le chargement ne fait rien', () async {
      final cards = FakeCardRepository();
      final cubit = _cubit(
        cardRepository: cards,
        accountRepository: _threeAccounts(),
      );
      addTearDown(cubit.close);

      await cubit.toggle('main');

      expect(cubit.state.status, CardDetailStatus.initial);
      expect(cards.ownedByAccountId, isEmpty);
    });
  });
}
