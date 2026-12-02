import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/app_logger.dart';
import '../../../domain/entities/card_display_style.dart';
import '../../../domain/entities/secondary_card_style.dart';
import '../../../domain/entities/unowned_card_style.dart';
import '../../../domain/usecase.dart';
import '../../../domain/usecases/get_card_display_style.dart';
import '../../../domain/usecases/save_card_display_style.dart';

/// ViewModel des réglages d'affichage des cartes, commun à toute
/// l'application.
///
/// Fourni une seule fois à la racine (voir `CartodexApp`), comme
/// `LanguageCubit` : la grille de chaque set lit son état (voir
/// `CardGrid`), et un changement fait depuis les paramètres s'applique
/// partout sans recharger quoi que ce soit.
///
/// [load] relit les réglages au démarrage (appelé dans `main.dart`,
/// avant le premier affichage), [selectUnowned] et [selectSecondaryOnly]
/// les modifient et les enregistrent. La règle entre les deux réglages
/// est portée par [CardDisplayStyle] : repasser les cartes non
/// possédées en grisé ramène aussi les cartes « secondaire seulement »
/// à leur rendu par défaut si elles étaient grisées.
class CardDisplayStyleCubit extends Cubit<CardDisplayStyle> {
  CardDisplayStyleCubit({
    required GetCardDisplayStyle getCardDisplayStyle,
    required SaveCardDisplayStyle saveCardDisplayStyle,
  })  : _getCardDisplayStyle = getCardDisplayStyle,
        _saveCardDisplayStyle = saveCardDisplayStyle,
        super(CardDisplayStyle.defaults);

  final GetCardDisplayStyle _getCardDisplayStyle;
  final SaveCardDisplayStyle _saveCardDisplayStyle;

  /// Relit les réglages enregistrés. Une lecture impossible n'empêche
  /// pas l'app de démarrer : elle garde les réglages par défaut.
  Future<void> load() async {
    final result = await _getCardDisplayStyle(const NoParams());
    result.fold(
      (failure) => AppLogger.log(
        'WARNING',
        "Style d'affichage des cartes illisible : ${failure.message}",
      ),
      emit,
    );
  }

  /// Change le rendu des cartes non possédées.
  Future<void> selectUnowned(UnownedCardStyle style) =>
      _apply(state.copyWith(unowned: style));

  /// Change le rendu des cartes possédées seulement par un compte
  /// secondaire. Un choix que [CardDisplayStyle.allows] refuse est
  /// ignoré (l'interface ne le propose de toute façon pas).
  Future<void> selectSecondaryOnly(SecondaryCardStyle style) async {
    if (!state.allows(style)) return;
    await _apply(state.copyWith(secondaryOnly: style));
  }

  /// Applique [style] tout de suite, puis l'enregistre. Un échec
  /// d'enregistrement ne revient pas en arrière : le réglage reste
  /// actif jusqu'au prochain lancement.
  Future<void> _apply(CardDisplayStyle style) async {
    if (style == state) return;
    emit(style);
    final result = await _saveCardDisplayStyle(style);
    result.fold(
      (failure) => AppLogger.log(
        'WARNING',
        "Style d'affichage des cartes non mémorisé : ${failure.message}",
      ),
      (_) {},
    );
  }
}
