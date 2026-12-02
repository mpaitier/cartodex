import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../repositories/user_preferences_repository.dart';
import '../usecase.dart';

/// Mémorise l'affichage ou le masquage du bandeau de coût en points de
/// booster, pour le retrouver au prochain lancement.
class SaveShowPackPointCost implements UseCase<void, bool> {
  const SaveShowPackPointCost(this._repository);

  final UserPreferencesRepository _repository;

  @override
  Future<Either<Failure, void>> call(bool show) {
    return _repository.saveShowPackPointCost(show);
  }
}
