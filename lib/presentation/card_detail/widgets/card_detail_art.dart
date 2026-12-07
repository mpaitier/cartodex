import 'package:flutter/material.dart';

import '../../../domain/entities/pokemon_card.dart';
import '../../../l10n/l10n.dart';
import 'card_art_image.dart';
import 'card_art_zoom_view.dart';

/// Illustration de la carte en grand, en haut du détail d'une carte.
///
/// Garde les proportions d'une carte TCG (63 × 88 mm) et ne dépasse
/// pas [_maxWidth] de large, pour rester entière à l'écran sur une
/// tablette. Un tap l'ouvre presque en plein écran
/// ([CardArtZoomView]), avec une animation [Hero] depuis sa place.
/// Sans URL d'illustration, il n'y a rien à agrandir : le tap est
/// désactivé.
class CardDetailArt extends StatelessWidget {
  const CardDetailArt({required this.card, super.key});

  /// Proportions d'une carte TCG : 63 mm de large pour 88 mm de haut.
  static const double _cardAspectRatio = 63 / 88;

  /// Largeur maximale de l'illustration, en points.
  static const double _maxWidth = 360;

  final PokemonCard card;

  /// Tag partagé avec [CardArtZoomView] pour l'animation [Hero].
  Object get _heroTag => 'card-art-${card.id}';

  String get _paddedNumber => card.localId.padLeft(3, '0');

  @override
  Widget build(BuildContext context) {
    final canZoom = card.imageUrl != null;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: AspectRatio(
          aspectRatio: _cardAspectRatio,
          child: Semantics(
            button: canZoom,
            label: context.l10n.cardDetailEnlargeArt,
            child: GestureDetector(
              onTap: canZoom ? () => _openZoom(context) : null,
              child: Hero(
                tag: _heroTag,
                child: CardArtImage(
                  imageUrl: card.imageUrl,
                  number: _paddedNumber,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openZoom(BuildContext context) {
    Navigator.of(context).push(
      CardArtZoomView.route(
        heroTag: _heroTag,
        imageUrl: card.imageUrl,
        number: _paddedNumber,
      ),
    );
  }
}
