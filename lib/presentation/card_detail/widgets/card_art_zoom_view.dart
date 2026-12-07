import 'package:flutter/material.dart';

import 'card_art_image.dart';

/// Illustration d'une carte agrandie presque en plein écran, sur un
/// fond sombre qui laisse deviner l'écran de détail derrière.
///
/// Ouverte par un tap sur l'illustration du détail
/// ([CardDetailArt][card_detail_art.dart]) via [route]. Un pincement
/// zoome encore (jusqu'à ×4), et un tap n'importe où ou le bouton de
/// fermeture en haut à droite ramène au détail.
///
/// L'illustration est enveloppée dans un [Hero] de même [heroTag] que
/// celle du détail : elle grandit depuis sa place au lieu d'apparaître
/// d'un coup. D'où une route de page transparente plutôt qu'une
/// popup : Flutter n'anime un [Hero] qu'entre deux routes de page.
class CardArtZoomView extends StatelessWidget {
  const CardArtZoomView({
    required this.heroTag,
    required this.imageUrl,
    required this.number,
    super.key,
  });

  /// Marge laissée autour de l'illustration : "presque" plein écran.
  static const double _margin = 24;

  /// Zoom maximal au pincement.
  static const double _maxScale = 4;

  final Object heroTag;
  final String? imageUrl;

  /// Numéro déjà mis en forme (ex: "086"), pour le repli.
  final String number;

  /// Route transparente qui affiche [CardArtZoomView] en fondu par
  /// dessus l'écran courant.
  static Route<void> route({
    required Object heroTag,
    required String? imageUrl,
    required String number,
  }) {
    return PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black87,
      pageBuilder: (context, animation, secondaryAnimation) => CardArtZoomView(
        heroTag: heroTag,
        imageUrl: imageUrl,
        number: number,
      ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final closeTooltip = MaterialLocalizations.of(context).closeButtonTooltip;
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pop(),
                child: Padding(
                  padding: const EdgeInsets.all(_margin),
                  child: InteractiveViewer(
                    maxScale: _maxScale,
                    child: Center(
                      child: Hero(
                        tag: heroTag,
                        child: CardArtImage(imageUrl: imageUrl, number: number),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: closeTooltip,
                color: Colors.white,
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
