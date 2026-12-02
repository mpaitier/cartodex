import 'package:cartodex/core/error/failures.dart';
import 'package:cartodex/domain/repositories/user_preferences_repository.dart';
import 'package:cartodex/domain/usecases/get_show_pack_point_cost.dart';
import 'package:cartodex/domain/usecases/save_show_pack_point_cost.dart';
import 'package:cartodex/presentation/pack_point_cost/bloc/pack_point_cost_visibility_cubit.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

/// Faux dépôt de préférences, en mémoire. [failing] fait échouer la
/// lecture et l'écriture du réglage. Étend [Fake] : les autres réglages
/// ne sont pas appelés ici.
class _FakePreferencesRepository extends Fake
    implements UserPreferencesRepository {
  _FakePreferencesRepository({this.stored, this.failing = false});

  bool? stored;
  final bool failing;
  int saveCount = 0;

  @override
  Future<Either<Failure, bool>> getShowPackPointCost() async {
    if (failing) return const Left(CacheFailure('lecture impossible'));
    return Right(stored ?? true);
  }

  @override
  Future<Either<Failure, void>> saveShowPackPointCost(bool show) async {
    if (failing) return const Left(CacheFailure('écriture impossible'));
    saveCount++;
    stored = show;
    return const Right(null);
  }
}

PackPointCostVisibilityCubit _cubit(_FakePreferencesRepository repository) =>
    PackPointCostVisibilityCubit(
      getShowPackPointCost: GetShowPackPointCost(repository),
      saveShowPackPointCost: SaveShowPackPointCost(repository),
    );

void main() {
  group('PackPointCostVisibilityCubit', () {
    test('affiche le bandeau par défaut', () {
      final cubit = _cubit(_FakePreferencesRepository());
      addTearDown(cubit.close);
      expect(cubit.state, isTrue);
    });

    test('load relit le choix enregistré', () async {
      final cubit = _cubit(_FakePreferencesRepository(stored: false));
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state, isFalse);
    });

    test('load en échec garde le bandeau affiché', () async {
      final cubit = _cubit(_FakePreferencesRepository(failing: true));
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state, isTrue);
    });

    test('setVisible change le réglage et l’enregistre', () async {
      final repository = _FakePreferencesRepository();
      final cubit = _cubit(repository);
      addTearDown(cubit.close);
      await cubit.setVisible(false);
      expect(cubit.state, isFalse);
      expect(repository.stored, isFalse);
    });

    test('un choix identique n’enregistre rien', () async {
      final repository = _FakePreferencesRepository();
      final cubit = _cubit(repository);
      addTearDown(cubit.close);
      await cubit.setVisible(true);
      expect(repository.saveCount, 0);
    });

    test('le choix reste actif même si l’enregistrement échoue', () async {
      final cubit = _cubit(_FakePreferencesRepository(failing: true));
      addTearDown(cubit.close);
      await cubit.setVisible(false);
      expect(cubit.state, isFalse);
    });
  });
}
