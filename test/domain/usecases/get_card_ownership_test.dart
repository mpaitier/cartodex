import 'package:cartodex/core/error/failures.dart';
import 'package:cartodex/domain/entities/card_account_ownership.dart';
import 'package:cartodex/domain/usecases/get_card_ownership.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_repositories.dart';

const _params = GetCardOwnershipParams(cardId: 'A1-1');

void main() {
  group('GetCardOwnership', () {
    test('sans compte, la liste est vide', () async {
      final useCase = GetCardOwnership(
        cardRepository: FakeCardRepository(),
        accountRepository: FakeAccountRepository(),
      );

      final result = await useCase(_params);

      expect(result.getOrElse(() => throw StateError('échec')), isEmpty);
    });

    test(
        'un élément par compte : principal en tête, puis les '
        'secondaires qui ont la carte, puis les autres', () async {
      final second = testAccount('second');
      final primary = testAccount('main', isPrimary: true);
      final third = testAccount('third');
      final useCase = GetCardOwnership(
        cardRepository: FakeCardRepository(
          ownedByAccountId: {
            'main': {'A1-1', 'A1-2'},
            'second': {'A1-2'},
            'third': {'A1-1'},
          },
        ),
        accountRepository: FakeAccountRepository(
          accounts: [second, primary, third],
        ),
      );

      final result = await useCase(_params);

      expect(
        result.getOrElse(() => throw StateError('échec')),
        [
          CardAccountOwnership(account: primary, ownsCard: true),
          CardAccountOwnership(account: third, ownsCard: true),
          CardAccountOwnership(account: second, ownsCard: false),
        ],
      );
    });

    test(
        'le principal reste en tête même sans la carte, '
        'et chaque groupe garde l’ordre de création', () async {
      final primary = testAccount('main', isPrimary: true);
      final b = testAccount('b');
      final c = testAccount('c');
      final d = testAccount('d');
      final e = testAccount('e');
      final useCase = GetCardOwnership(
        cardRepository: FakeCardRepository(
          ownedByAccountId: {
            'c': {'A1-1'},
            'e': {'A1-1'},
          },
        ),
        accountRepository: FakeAccountRepository(
          accounts: [b, c, primary, d, e],
        ),
      );

      final result = await useCase(_params);

      expect(
        result
            .getOrElse(() => throw StateError('échec'))
            .map((ownership) => ownership.account.id),
        ['main', 'c', 'e', 'b', 'd'],
      );
    });

    test('échec de lecture des comptes', () async {
      const failure = CacheFailure('comptes illisibles');
      final useCase = GetCardOwnership(
        cardRepository: FakeCardRepository(),
        accountRepository: FakeAccountRepository(failure: failure),
      );

      final result = await useCase(_params);

      expect(result.fold((f) => f, (_) => null), failure);
    });

    test('échec de lecture de la possession d’un compte', () async {
      final useCase = GetCardOwnership(
        cardRepository: FakeCardRepository()..failingAccountId = 'second',
        accountRepository: FakeAccountRepository(
          accounts: [
            testAccount('main', isPrimary: true),
            testAccount('second'),
          ],
        ),
      );

      final result = await useCase(_params);

      expect(result.isLeft(), isTrue);
    });
  });
}
