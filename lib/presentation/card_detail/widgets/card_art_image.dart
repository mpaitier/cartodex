import 'package:flutter/material.dart';

import '../../../core/images/card_image_provider.dart';
import '../../../core/utils/app_logger.dart';
import '../../card_display/widgets/card_number_placeholder.dart';

/// Illustration d'une carte en grand, en couleur, sans recadrage
/// (`BoxFit.contain`).
///
/// Partagée par le détail d'une carte ([CardDetailArt][card_detail_art.dart])
/// et son agrandissement ([CardArtZoomView][card_art_zoom_view.dart]) :
/// les deux passent par [CardImageProvider.fullSize], l'image décodée
/// pour le détail sert donc aussi à l'agrandissement.
///
/// L'illustration reste en couleur quelle que soit la possession :
/// l'écran de détail sert à regarder la carte, la possession est
/// indiquée compte par compte juste en dessous.
///
/// Repli sur le numéro de la carte en grand ([CardNumberPlaceholder])
/// tant qu'aucune URL n'est connue ou si le chargement échoue, comme
/// dans la grille. L'échec est logué (voir [AppLogger]).
class CardArtImage extends StatelessWidget {
  const CardArtImage({required this.imageUrl, required this.number, super.key});

  final String? imageUrl;

  /// Numéro déjà mis en forme (ex: "086"), pour le repli.
  final String number;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null) {
      return CardNumberPlaceholder(owned: true, number: number);
    }
    return Image(
      image: CardImageProvider.fullSize(url),
      fit: BoxFit.contain,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (frame == null && !wasSynchronouslyLoaded) {
          return const Center(child: CircularProgressIndicator());
        }
        return child;
      },
      errorBuilder: (context, error, stackTrace) {
        AppLogger.log('ERROR', 'Carte #$number introuvable : $url ($error)');
        return CardNumberPlaceholder(owned: true, number: number);
      },
    );
  }
}
