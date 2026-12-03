import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../repositories/user_preferences_repository.dart';
import '../usecase.dart';

/// Lit si le bandeau de coût en points de booster doit être affiché
/// dans le détail d'un set. Vaut `true` tant que l'utilisateur ne l'a
/// pas masqué.
class GetShowPackPointCost implements UseCase<bool, NoParams> {
  const GetShowPackPointCost(this._repository);

  final UserPreferencesRepository _repository;

  @override
  Future<Either<Failure, bool>> call(NoParams params) {
    return _repository.getShowPackPointCost();
  }
}
