import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../domain/entities/card_set.dart';
import '../../../domain/entities/pokemon_card.dart';
import '../bloc/card_detail_cubit.dart';
import '../bloc/card_detail_state.dart';
import '../widgets/card_detail_art.dart';
import '../widgets/card_detail_header.dart';
import '../widgets/card_owners_section.dart';

/// Écran de détail d'une carte, ouvert par un appui long sur une
/// carte de la grille d'un set.
///
/// Barre du haut : flèche de retour, puis l'en-tête
/// ([CardDetailHeader]) avec le logo du set, le nom de la carte et son
/// numéro avec sa rareté. Dessous, l'illustration en grand
/// ([CardDetailArt]), qu'un tap ouvre presque en plein écran, puis les
/// comptes qui possèdent la carte ([CardOwnersSection]). Un tap sur un
/// compte bascule sa possession ; un échec d'écriture s'affiche en
/// SnackBar.
///
/// [card] et [set] sont passés tels quels par la grille, déjà chargés :
/// l'en-tête et l'illustration s'affichent tout de suite, seule la
/// possession par compte est lue par [CardDetailCubit].
class CardDetailPage extends StatelessWidget {
  const CardDetailPage({required this.card, required this.set, super.key});

  final PokemonCard card;
  final CardSet set;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CardDetailCubit>()..load(card.id),
      child: _CardDetailView(card: card, set: set),
    );
  }
}

class _CardDetailView extends StatelessWidget {
  const _CardDetailView({required this.card, required this.set});

  final PokemonCard card;
  final CardSet set;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: card.name,
      titleWidget: CardDetailHeader(card: card, set: set),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          CardDetailArt(card: card),
          const SizedBox(height: 24),
          BlocConsumer<CardDetailCubit, CardDetailState>(
            listenWhen: (previous, current) =>
                current.status == CardDetailStatus.loaded &&
                current.errorMessage != null &&
                current.errorMessage != previous.errorMessage,
            listener: (context, state) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            },
            builder: (context, state) => CardOwnersSection(
              state: state,
              onRetry: () => context.read<CardDetailCubit>().load(card.id),
              onToggle: (accountId) =>
                  context.read<CardDetailCubit>().toggle(accountId),
            ),
          ),
        ],
      ),
    );
  }
}
