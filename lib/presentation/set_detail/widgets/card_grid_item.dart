import 'package:flutter/material.dart';

import '../../../core/constants/card_rarities.dart';
import '../../../core/images/card_image_provider.dart';
import '../../../core/theme/app_color_filters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_logger.dart';
import '../../../core/widgets/card_rarity_icon.dart';
import '../../../core/widgets/diagonal_grayscale_split.dart';
import '../../../core/widgets/diagonal_half.dart';
import '../../../domain/entities/card_display_style.dart';
import '../../../domain/entities/pokemon_card.dart';
import '../../../domain/entities/secondary_card_style.dart';
import '../../../domain/entities/unowned_card_style.dart';

/// Une tuile de la grille de cartes : illustration centrée, nom,
/// numéro et rareté, et un badge de possession.
///
/// Le nom suit la langue de l'app : le nom français quand le
/// référentiel en fournit un et que l'app est en français, le nom
/// anglais sinon (voir `PokemonCard.localizedName`).
///
/// L'illustration reflète la possession d'un coup d'œil, même sans
/// regarder le badge :
/// - possédée par le compte principal : toujours en couleur ;
/// - possédée seulement par un compte secondaire : selon
///   [CardDisplayStyle.secondaryOnly], coupée en deux en diagonale
///   (moitié haute ou basse en couleur, l'autre grisée) ou entièrement
///   grisée ;
/// - possédée par personne : selon [CardDisplayStyle.unowned],
///   entièrement grisée ou remplacée par son numéro.
///
/// Les deux réglages viennent de [displayStyle] (choisis dans les
/// paramètres, voir `CardDisplayStyleCubit`).
///
/// En mode [compact] (grille à 5 colonnes, voir `CardGridDensity`),
/// seuls l'illustration et le badge (réduit) restent : le texte ne
/// tiendrait pas dans une tuile aussi étroite.
///
/// Composant purement visuel, sans connaissance du Bloc parent :
/// le tap simple (compte principal) remonte via [onTap], le
/// double-tap (choix d'un compte secondaire) via [onDoubleTap].
class CardGridItem extends StatelessWidget {
  const CardGridItem({
    required this.card,
    required this.ownedByPrimary,
    required this.ownedBySecondary,
    required this.onTap,
    required this.onDoubleTap,
    this.displayStyle = CardDisplayStyle.defaults,
    this.compact = false,
    super.key,
  });

  final PokemonCard card;
  final bool ownedByPrimary;
  final bool ownedBySecondary;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;

  /// Rendu des cartes non possédées et des cartes « secondaire
  /// seulement ».
  final CardDisplayStyle displayStyle;

  /// Vrai pour la grille dense : texte masqué, badge réduit.
  final bool compact;

  /// Numéro sur 3 chiffres (ex: "007"), quelle que soit la largeur
  /// du numéro brut renvoyé par la source. Affiché à la fois dans
  /// le texte sous l'illustration, et en grand à la place de
  /// celle-ci quand elle ne charge pas (voir [_NumberFallback]).
  String get _paddedNumber => card.localId.padLeft(3, '0');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final owned = ownedByPrimary || ownedBySecondary;
    final rarity = CardRarity.fromCode(card.rarity);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: _CardArt(
                    imageUrl: card.imageUrl,
                    owned: owned,
                    secondaryOnly: ownedBySecondary && !ownedByPrimary,
                    displayStyle: displayStyle,
                    number: _paddedNumber,
                    compact: compact,
                  ),
                ),
                if (!compact)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.localizedName(
                            Localizations.localeOf(context).languageCode,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '#$_paddedNumber',
                              style: theme.textTheme.labelSmall,
                            ),
                            if (rarity != null)
                              CardRarityIcon(rarity: rarity, size: 10),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            Positioned(
              top: compact ? 2 : 4,
              right: compact ? 2 : 4,
              child: _OwnershipBadge(
                ownedByPrimary: ownedByPrimary,
                ownedBySecondary: ownedBySecondary,
                compact: compact,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Illustration de la carte, centrée sans être recadrée
/// (`BoxFit.contain`, quelle que soit la proportion de l'image
/// renvoyée par pocketcards.net). [imageUrl] est reconstruit à
/// partir de la convention de nommage du site (voir
/// `CardModel.fromJson` et `PocketCardsImageSlug`), sans certitude
/// absolue sur son exactitude pour chaque carte : si le chargement
/// échoue, ou tant qu'aucune URL n'est disponible, retombe sur le
/// numéro de la carte affiché en grand plutôt qu'une icône
/// générique identique pour toutes les cartes. Le fond est plus
/// marqué quand la carte est possédée.
///
/// Quand [displayStyle] demande le numéro pour les cartes non
/// possédées, une carte que personne n'a ne charge pas son image du
/// tout : elle affiche directement [_NumberFallback], sans log.
///
/// L'image passe par [CardImageProvider], la même source que le
/// préchargement du détail d'un set (`CardImagesPreloader`) : une
/// carte préchargée s'affiche donc tout de suite, sans rond de
/// chargement. Tant que la première image n'est pas prête, un rond de
/// chargement occupe la tuile.
///
/// Le grisage est appliqué dans `frameBuilder`, une fois l'image
/// obtenue (voir [_applyOwnershipFilter]) : le chargement, le
/// placeholder et les logs ne sont faits qu'une seule fois, même
/// quand [DiagonalGrayscaleSplit] dessine l'image deux fois.
///
/// Chaque URL tentée est loguée (voir [AppLogger]) : en INFO au
/// moment de la construction, en ERROR si l'image échoue à se
/// charger — le but est de pouvoir vérifier d'un coup
/// d'œil dans la console si le lien reconstruit est correct, sans
/// devoir copier-coller chaque URL à la main.
class _CardArt extends StatelessWidget {
  const _CardArt({
    required this.imageUrl,
    required this.owned,
    required this.secondaryOnly,
    required this.displayStyle,
    required this.number,
    required this.compact,
  });

  final String? imageUrl;
  final bool owned;

  /// Possédée par au moins un compte secondaire, mais pas par le
  /// compte principal.
  final bool secondaryOnly;

  final CardDisplayStyle displayStyle;

  final String number;
  final bool compact;

  /// Vrai si la carte n'est à personne et que le réglage demande son
  /// numéro à la place de l'illustration.
  bool get _showsNumberInsteadOfArt =>
      !owned && displayStyle.unowned == UnownedCardStyle.number;

  /// Grisage de l'illustration selon la possession : rien pour une
  /// carte du compte principal, tout pour une carte possédée par
  /// personne (le cas du numéro est traité avant, dans [build]), et
  /// selon [CardDisplayStyle.secondaryOnly] pour une carte possédée
  /// seulement par un secondaire.
  Widget _applyOwnershipFilter(Widget image) {
    if (!owned) return _grayscale(image);
    if (!secondaryOnly) return image;
    switch (displayStyle.secondaryOnly) {
      case SecondaryCardStyle.bottomColored:
        return DiagonalGrayscaleSplit(child: image);
      case SecondaryCardStyle.topColored:
        return DiagonalGrayscaleSplit(
          grayscaleHalf: DiagonalHalf.lower,
          child: image,
        );
      case SecondaryCardStyle.grayscale:
        return _grayscale(image);
    }
  }

  static Widget _grayscale(Widget image) {
    return ColorFiltered(
      colorFilter: AppColorFilters.grayscale,
      child: image,
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || _showsNumberInsteadOfArt) {
      return _NumberFallback(owned: owned, number: number);
    }
    AppLogger.log('INFO', 'Carte #$number : $url');
    return ColoredBox(
      color: owned ? Colors.black12 : Colors.black.withValues(alpha: 0.04),
      child: Padding(
        padding: EdgeInsets.all(compact ? 2 : 4),
        child: Image(
          image: CardImageProvider.of(url),
          fit: BoxFit.contain,
          alignment: Alignment.center,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            // Déjà en mémoire (préchargée ou vue récemment) : affichée
            // tout de suite. Sinon, rond de chargement jusqu'à la
            // première image.
            if (frame == null && !wasSynchronouslyLoaded) {
              return const _LoadingPlaceholder();
            }
            return _applyOwnershipFilter(child);
          },
          errorBuilder: (context, error, stackTrace) {
            // L'URL et l'erreur exacte permettent de tester le lien
            // directement dans un navigateur (voir AppLogger, qui ne
            // s'exécute qu'en debug).
            AppLogger.log(
              'ERROR',
              'Carte #$number introuvable : $url ($error)',
            );
            return _NumberFallback(owned: owned, number: number);
          },
        ),
      ),
    );
  }
}

/// Rond de chargement affiché dans la tuile tant que l'illustration
/// n'est pas prête.
class _LoadingPlaceholder extends StatelessWidget {
  const _LoadingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}

class _NumberFallback extends StatelessWidget {
  const _NumberFallback({required this.owned, required this.number});

  final bool owned;
  final String number;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: owned ? Colors.black12 : Colors.black.withValues(alpha: 0.04),
      child: Center(
        child: Text(
          number,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: owned ? null : Theme.of(context).disabledColor,
              ),
        ),
      ),
    );
  }
}

/// Badge de possession affiché sur chaque tuile.
///
/// Le principal l'emporte visuellement si la carte est possédée à
/// la fois par le compte principal et par un compte secondaire :
/// violet profond (tap simple) prioritaire sur jaune (double-tap,
/// compte secondaire), lui-même prioritaire sur le badge rouge pâle
/// des cartes que personne ne possède ([AppColors.missingCards]).
/// L'icône du badge secondaire est foncée : le blanc ne se lit pas
/// sur du jaune. En mode [compact], le badge est réduit pour ne pas
/// masquer l'illustration.
class _OwnershipBadge extends StatelessWidget {
  const _OwnershipBadge({
    required this.ownedByPrimary,
    required this.ownedBySecondary,
    required this.compact,
  });

  final bool ownedByPrimary;
  final bool ownedBySecondary;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = compact ? 9.0 : 12.0;
    final iconSize = compact ? 11.0 : 14.0;
    if (ownedByPrimary) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.ownedByPrimaryAccount,
        child: Icon(Icons.check, size: iconSize, color: Colors.white),
      );
    }
    if (ownedBySecondary) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.ownedBySecondaryAccount,
        child: Icon(
          Icons.arrow_upward,
          size: iconSize,
          color: AppColors.onOwnedBySecondaryAccount,
        ),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.missingCards,
      child: Icon(Icons.add, size: iconSize, color: Colors.white),
    );
  }
}