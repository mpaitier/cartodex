import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/card_display_style.dart';
import '../repositories/user_preferences_repository.dart';
import '../usecase.dart';

/// Lit les réglages d'affichage des cartes choisis lors d'un lancement
/// précédent. Renvoie [CardDisplayStyle.defaults] pour tout réglage
/// jamais choisi.
class GetCardDisplayStyle implements UseCase<CardDisplayStyle, NoParams> {
  const GetCardDisplayStyle(this._repository);

  final UserPreferencesRepository _repository;

  @override
  Future<Either<Failure, CardDisplayStyle>> call(NoParams params) {
    return _repository.getCardDisplayStyle();
  }
}
