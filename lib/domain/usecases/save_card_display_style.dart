import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/card_display_style.dart';
import '../repositories/user_preferences_repository.dart';
import '../usecase.dart';

/// Mémorise les réglages d'affichage des cartes, pour les retrouver au
/// prochain lancement.
class SaveCardDisplayStyle implements UseCase<void, CardDisplayStyle> {
  const SaveCardDisplayStyle(this._repository);

  final UserPreferencesRepository _repository;

  @override
  Future<Either<Failure, void>> call(CardDisplayStyle style) {
    return _repository.saveCardDisplayStyle(style);
  }
}
