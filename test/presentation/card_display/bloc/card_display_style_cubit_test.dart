import 'package:cartodex/core/error/failures.dart';
import 'package:cartodex/domain/entities/card_display_style.dart';
import 'package:cartodex/domain/entities/secondary_card_style.dart';
import 'package:cartodex/domain/entities/unowned_card_style.dart';
import 'package:cartodex/domain/repositories/user_preferences_repository.dart';
import 'package:cartodex/domain/usecases/get_card_display_style.dart';
import 'package:cartodex/domain/usecases/save_card_display_style.dart';
import 'package:cartodex/presentation/card_display/bloc/card_display_style_cubit.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

/// Faux dépôt de préférences, en mémoire. [failing] fait échouer
/// toutes les lectures et écritures du style des cartes. Seuls ces deux
/// réglages sont implémentés : le reste n'est pas appelé ici.
class _FakePreferencesRepository extends Fake
    implements UserPreferencesRepository {
  _FakePreferencesRepository({this.stored, this.failing = false});

  CardDisplayStyle? stored;
  final bool failing;
  int saveCount = 0;

  @override
  Future<Either<Failure, CardDisplayStyle>> getCardDisplayStyle() async {
    if (failing) return const Left(CacheFailure('lecture impossible'));
    return Right(stored ?? CardDisplayStyle.defaults);
  }

  @override
  Future<Either<Failure, void>> saveCardDisplayStyle(
    CardDisplayStyle style,
  ) async {
    if (failing) return const Left(CacheFailure('écriture impossible'));
    saveCount++;
    stored = style;
    return const Right(null);
  }
}

CardDisplayStyleCubit _cubit(_FakePreferencesRepository repository) =>
    CardDisplayStyleCubit(
      getCardDisplayStyle: GetCardDisplayStyle(repository),
      saveCardDisplayStyle: SaveCardDisplayStyle(repository),
    );

void main() {
  group('CardDisplayStyleCubit', () {
    test('démarre sur les réglages par défaut', () {
      final cubit = _cubit(_FakePreferencesRepository());
      addTearDown(cubit.close);
      expect(cubit.state, CardDisplayStyle.defaults);
    });

    test('load relit les réglages enregistrés', () async {
      final stored = CardDisplayStyle(
        unowned: UnownedCardStyle.number,
        secondaryOnly: SecondaryCardStyle.grayscale,
      );
      final cubit = _cubit(_FakePreferencesRepository(stored: stored));
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state, stored);
    });

    test('load en échec garde les réglages par défaut', () async {
      final cubit = _cubit(_FakePreferencesRepository(failing: true));
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state, CardDisplayStyle.defaults);
    });

    test('selectUnowned change le rendu et l’enregistre', () async {
      final repository = _FakePreferencesRepository();
      final cubit = _cubit(repository);
      addTearDown(cubit.close);
      await cubit.selectUnowned(UnownedCardStyle.number);
      expect(cubit.state.unowned, UnownedCardStyle.number);
      expect(repository.stored?.unowned, UnownedCardStyle.number);
    });

    test('selectSecondaryOnly ignore le grisé sans numéro', () async {
      final repository = _FakePreferencesRepository();
      final cubit = _cubit(repository);
      addTearDown(cubit.close);
      await cubit.selectSecondaryOnly(SecondaryCardStyle.grayscale);
      expect(cubit.state, CardDisplayStyle.defaults);
      expect(repository.saveCount, 0);
    });

    test('repasser les non possédées en grisé corrige le secondaire',
        () async {
      final repository = _FakePreferencesRepository();
      final cubit = _cubit(repository);
      addTearDown(cubit.close);
      await cubit.selectUnowned(UnownedCardStyle.number);
      await cubit.selectSecondaryOnly(SecondaryCardStyle.grayscale);
      expect(cubit.state.secondaryOnly, SecondaryCardStyle.grayscale);

      await cubit.selectUnowned(UnownedCardStyle.grayscale);
      expect(cubit.state.secondaryOnly, SecondaryCardStyle.bottomColored);
      expect(repository.stored, cubit.state);
    });

    test('un choix identique n’enregistre rien', () async {
      final repository = _FakePreferencesRepository();
      final cubit = _cubit(repository);
      addTearDown(cubit.close);
      await cubit.selectUnowned(UnownedCardStyle.grayscale);
      expect(repository.saveCount, 0);
    });

    test('le choix reste actif même si l’enregistrement échoue', () async {
      final cubit = _cubit(_FakePreferencesRepository(failing: true));
      addTearDown(cubit.close);
      await cubit.selectSecondaryOnly(SecondaryCardStyle.topColored);
      expect(cubit.state.secondaryOnly, SecondaryCardStyle.topColored);
    });
  });
}
