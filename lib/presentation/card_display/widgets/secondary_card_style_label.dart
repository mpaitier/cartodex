import '../../../domain/entities/secondary_card_style.dart';
import '../../../l10n/l10n.dart';

/// Libellé affiché pour chaque rendu des cartes possédées seulement par
/// un compte secondaire. Gardé côté présentation : l'énumération du
/// domaine ne porte aucun texte d'interface.
extension SecondaryCardStyleLabel on SecondaryCardStyle {
  String label(AppLocalizations l10n) {
    switch (this) {
      case SecondaryCardStyle.bottomColored:
        return l10n.secondaryCardStyleBottomColored;
      case SecondaryCardStyle.topColored:
        return l10n.secondaryCardStyleTopColored;
      case SecondaryCardStyle.grayscale:
        return l10n.cardStyleGrayscale;
    }
  }
}
