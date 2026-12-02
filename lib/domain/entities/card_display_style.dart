import 'package:equatable/equatable.dart';

import 'secondary_card_style.dart';
import 'unowned_card_style.dart';

/// Les deux réglages d'affichage des cartes de la grille d'un set :
/// le rendu des cartes que personne ne possède ([unowned]) et celui
/// des cartes possédées seulement par un compte secondaire
/// ([secondaryOnly]). Les cartes du compte principal restent toujours
/// en couleur.
///
/// Les deux réglages dépendent l'un de l'autre : griser entièrement
/// une carte « secondaire seulement » n'est permis que si les cartes
/// non possédées affichent leur numéro, sinon les deux auraient le même
/// rendu et on ne les distinguerait plus (voir [allows]). Le
/// constructeur garantit cette règle : une combinaison interdite (par
/// exemple relue depuis le stockage, ou après un retour au grisage pour
/// les cartes non possédées) remplace [secondaryOnly] par sa valeur par
/// défaut, [SecondaryCardStyle.bottomColored].
class CardDisplayStyle extends Equatable {
  factory CardDisplayStyle({
    UnownedCardStyle unowned = UnownedCardStyle.grayscale,
    SecondaryCardStyle secondaryOnly = SecondaryCardStyle.bottomColored,
  }) {
    final allowed = isSecondaryStyleAllowed(secondaryOnly, unowned: unowned);
    return CardDisplayStyle._(
      unowned,
      allowed ? secondaryOnly : _defaultSecondaryOnly,
    );
  }

  const CardDisplayStyle._(this.unowned, this.secondaryOnly);

  /// Réglages par défaut : cartes non possédées grisées, cartes
  /// « secondaire seulement » en couleur sur leur moitié basse.
  static const CardDisplayStyle defaults = CardDisplayStyle._(
    UnownedCardStyle.grayscale,
    _defaultSecondaryOnly,
  );

  static const SecondaryCardStyle _defaultSecondaryOnly =
      SecondaryCardStyle.bottomColored;

  final UnownedCardStyle unowned;
  final SecondaryCardStyle secondaryOnly;

  /// Vrai si [style] peut être choisi pour les cartes « secondaire
  /// seulement » quand les cartes non possédées utilisent [unowned].
  /// Seul [SecondaryCardStyle.grayscale] est soumis à condition.
  static bool isSecondaryStyleAllowed(
    SecondaryCardStyle style, {
    required UnownedCardStyle unowned,
  }) {
    return style != SecondaryCardStyle.grayscale ||
        unowned == UnownedCardStyle.number;
  }

  /// [isSecondaryStyleAllowed] avec le réglage [unowned] actuel.
  bool allows(SecondaryCardStyle style) =>
      isSecondaryStyleAllowed(style, unowned: unowned);

  /// Copie avec les valeurs données, en repassant par le constructeur :
  /// la règle de [allows] s'applique aussi au résultat.
  CardDisplayStyle copyWith({
    UnownedCardStyle? unowned,
    SecondaryCardStyle? secondaryOnly,
  }) {
    return CardDisplayStyle(
      unowned: unowned ?? this.unowned,
      secondaryOnly: secondaryOnly ?? this.secondaryOnly,
    );
  }

  @override
  List<Object?> get props => [unowned, secondaryOnly];
}
