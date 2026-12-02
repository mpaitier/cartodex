import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/images/card_image_provider.dart';
import '../../../domain/entities/card_display_style.dart';
import '../../../domain/entities/secondary_card_style.dart';
import '../../../domain/entities/unowned_card_style.dart';
import 'card_number_placeholder.dart';
import 'card_ownership_filter.dart';

/// Miniature d'une carte d'exemple (Milotic ex, voir
/// [AppConstants.cardStylePreviewImageUrl]) rendue avec un style
/// d'affichage, pour voir le résultat avant de le choisir.
///
/// Deux constructeurs, un par réglage :
/// - [CardStylePreview.unowned] montre la carte comme si personne ne la
///   possédait ;
/// - [CardStylePreview.secondary] la montre comme si seul un compte
///   secondaire la possédait.
///
/// Le rendu passe par les mêmes composants que la grille d'un set
/// ([CardOwnershipFilter], [CardNumberPlaceholder]) : l'aperçu ne peut
/// pas diverger de ce qu'on verra ensuite. L'image passe aussi par
/// [CardImageProvider] : elle est téléchargée une fois puis reprise du
/// cache pour toutes les miniatures.
class CardStylePreview extends StatelessWidget {
  const CardStylePreview.unowned(
    UnownedCardStyle style, {
    this.width = _defaultWidth,
    super.key,
  })  : _unownedStyle = style,
        _secondaryStyle = null;

  const CardStylePreview.secondary(
    SecondaryCardStyle style, {
    this.width = _defaultWidth,
    super.key,
  })  : _unownedStyle = null,
        _secondaryStyle = style;

  static const double _defaultWidth = 44;

  /// Proportions d'une carte de TCG Pocket (largeur / hauteur).
  static const double _cardAspectRatio = 367 / 512;

  /// Largeur de la miniature ; la hauteur suit les proportions d'une
  /// carte.
  final double width;

  final UnownedCardStyle? _unownedStyle;
  final SecondaryCardStyle? _secondaryStyle;

  bool get _owned => _secondaryStyle != null;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: _cardAspectRatio,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: _content(),
        ),
      ),
    );
  }

  Widget _content() {
    if (_unownedStyle == UnownedCardStyle.number) {
      return const CardNumberPlaceholder(
        owned: false,
        number: AppConstants.cardStylePreviewNumber,
      );
    }
    return Image(
      image: CardImageProvider.of(AppConstants.cardStylePreviewImageUrl),
      fit: BoxFit.contain,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (frame == null && !wasSynchronouslyLoaded) {
          return const _PreviewLoading();
        }
        return CardOwnershipFilter(
          owned: _owned,
          secondaryOnly: _owned,
          secondaryStyle:
              _secondaryStyle ?? CardDisplayStyle.defaults.secondaryOnly,
          child: child,
        );
      },
      // Hors ligne avant tout téléchargement : le numéro, pour garder
      // une miniature à la bonne taille plutôt qu'un trou.
      errorBuilder: (context, error, stackTrace) => CardNumberPlaceholder(
        owned: _owned,
        number: AppConstants.cardStylePreviewNumber,
      ),
    );
  }
}

/// Petit rond de chargement à la taille de la miniature.
class _PreviewLoading extends StatelessWidget {
  const _PreviewLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 14,
        height: 14,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}
