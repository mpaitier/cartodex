import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/pokemon_card.dart';
import '../../card_display/bloc/card_display_style_cubit.dart';
import 'card_grid_density.dart';
import 'card_grid_item.dart';

/// Grille des cartes d'un set (déjà filtrées par booster si besoin).
///
/// Extraite dans son propre composant pour garder l'écran centré
/// sur l'orchestration des états du Bloc plutôt que sur la mise en
/// page. [density] fixe le nombre de colonnes et le niveau de détail
/// des tuiles (voir [CardGridDensity]).
///
/// Le rendu des cartes non possédées et « secondaire seulement » vient
/// de [CardDisplayStyleCubit], fourni à la racine : un changement fait
/// dans les paramètres redessine la grille tout de suite. Lu ici une
/// seule fois pour toute la grille, et transmis à chaque
/// [CardGridItem], qui reste un composant purement visuel.
class CardGrid extends StatelessWidget {
  const CardGrid({
    required this.cards,
    required this.primaryOwnedCardIds,
    required this.secondaryOwnedCardIds,
    required this.onTap,
    required this.onDoubleTap,
    required this.onLongPress,
    this.density = CardGridDensity.comfortable,
    super.key,
  });

  final List<PokemonCard> cards;

  /// Cartes possédées par le compte principal (tap simple).
  final Set<String> primaryOwnedCardIds;

  /// Cartes possédées par au moins un compte secondaire (peu
  /// importe lequel, ici — le détail se choisit dans le popup
  /// ouvert par [onDoubleTap]).
  final Set<String> secondaryOwnedCardIds;

  final ValueChanged<String> onTap;
  final ValueChanged<String> onDoubleTap;

  /// Appui long sur une carte : reçoit la carte entière, pas seulement
  /// son id, pour que son détail s'affiche sans rien relire.
  final ValueChanged<PokemonCard> onLongPress;

  final CardGridDensity density;

  @override
  Widget build(BuildContext context) {
    final displayStyle = context.watch<CardDisplayStyleCubit>().state;
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: density.columns,
        mainAxisSpacing: density.spacing,
        crossAxisSpacing: density.spacing,
        childAspectRatio: density.childAspectRatio,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        return CardGridItem(
          card: card,
          ownedByPrimary: primaryOwnedCardIds.contains(card.id),
          ownedBySecondary: secondaryOwnedCardIds.contains(card.id),
          displayStyle: displayStyle,
          compact: density.isCompact,
          onTap: () => onTap(card.id),
          onDoubleTap: () => onDoubleTap(card.id),
          onLongPress: () => onLongPress(card),
        );
      },
    );
  }
}