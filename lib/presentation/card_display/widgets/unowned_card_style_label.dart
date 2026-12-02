import '../../../domain/entities/unowned_card_style.dart';
import '../../../l10n/l10n.dart';

/// Libellé affiché pour chaque rendu des cartes non possédées. Gardé
/// côté présentation : l'énumération du domaine ne porte aucun texte
/// d'interface.
extension UnownedCardStyleLabel on UnownedCardStyle {
  String label(AppLocalizations l10n) {
    switch (this) {
      case UnownedCardStyle.grayscale:
        return l10n.cardStyleGrayscale;
      case UnownedCardStyle.number:
        return l10n.unownedCardStyleNumber;
    }
  }
}
