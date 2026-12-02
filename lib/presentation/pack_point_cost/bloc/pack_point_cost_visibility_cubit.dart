import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/app_logger.dart';
import '../../../domain/usecase.dart';
import '../../../domain/usecases/get_show_pack_point_cost.dart';
import '../../../domain/usecases/save_show_pack_point_cost.dart';

/// ViewModel du réglage « Coût en points de booster » : vrai quand le
/// bandeau `PackPointCostBanner` est affiché dans le détail d'un set.
///
/// Fourni une seule fois à la racine (voir `CartodexApp`), comme
/// `CardDisplayStyleCubit` : le détail d'un set lit son état, et le
/// toggle des paramètres s'applique tout de suite, y compris à un set
/// encore ouvert en dessous dans la pile de navigation.
///
/// [load] relit le réglage au démarrage (appelé dans `main.dart`),
/// [setVisible] le modifie et l'enregistre. Affiché par défaut.
class PackPointCostVisibilityCubit extends Cubit<bool> {
  PackPointCostVisibilityCubit({
    required GetShowPackPointCost getShowPackPointCost,
    required SaveShowPackPointCost saveShowPackPointCost,
  })  : _getShowPackPointCost = getShowPackPointCost,
        _saveShowPackPointCost = saveShowPackPointCost,
        super(true);

  final GetShowPackPointCost _getShowPackPointCost;
  final SaveShowPackPointCost _saveShowPackPointCost;

  /// Relit le réglage enregistré. Une lecture impossible garde le
  /// bandeau affiché.
  Future<void> load() async {
    final result = await _getShowPackPointCost(const NoParams());
    result.fold(
      (failure) => AppLogger.log(
        'WARNING',
        'Affichage du coût en points illisible : ${failure.message}',
      ),
      emit,
    );
  }

  /// Affiche ([visible] vrai) ou masque le bandeau, tout de suite, puis
  /// enregistre le choix. Un échec d'enregistrement ne revient pas en
  /// arrière : le choix reste actif jusqu'au prochain lancement.
  Future<void> setVisible(bool visible) async {
    if (visible == state) return;
    emit(visible);
    final result = await _saveShowPackPointCost(visible);
    result.fold(
      (failure) => AppLogger.log(
        'WARNING',
        'Affichage du coût en points non mémorisé : ${failure.message}',
      ),
      (_) {},
    );
  }
}
