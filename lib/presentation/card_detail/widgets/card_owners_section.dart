import 'package:flutter/material.dart';

import '../../../core/widgets/app_error_view.dart';
import '../../../l10n/l10n.dart';
import '../bloc/card_detail_state.dart';
import 'card_owner_tile.dart';
import 'card_owners_header.dart';

/// Section « Comptes » du détail d'une carte : quels comptes possèdent
/// la carte, un par ligne ([CardOwnerTile]). Le principal est toujours
/// en tête, suivi des secondaires qui ont la carte puis des autres.
///
/// Suit [state] : rond de chargement, erreur avec « Réessayer »
/// ([onRetry]), message quand aucun compte n'existe encore, ou la
/// liste. Un tap sur un compte remonte son id via [onToggle].
/// Composant purement visuel, sans connaissance du Cubit.
class CardOwnersSection extends StatelessWidget {
  const CardOwnersSection({
    required this.state,
    required this.onRetry,
    required this.onToggle,
    super.key,
  });

  final CardDetailState state;
  final VoidCallback onRetry;

  /// Tap sur un compte : reçoit l'id du compte dont la possession
  /// doit basculer.
  final ValueChanged<String> onToggle;

  bool get _showsCount =>
      state.status == CardDetailStatus.loaded && state.ownerships.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CardOwnersHeader(
          ownerCount: _showsCount ? state.ownerCount : null,
          accountCount: _showsCount ? state.ownerships.length : null,
        ),
        const SizedBox(height: 8),
        _content(context),
      ],
    );
  }

  Widget _content(BuildContext context) {
    final l10n = context.l10n;
    if (state.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.status == CardDetailStatus.failure) {
      return AppErrorView(
        message: state.errorMessage ?? l10n.genericError,
        onRetry: onRetry,
      );
    }
    if (state.ownerships.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          l10n.cardDetailNoAccount,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }
    return Column(
      children: [
        for (final ownership in state.ownerships)
          CardOwnerTile(
            ownership: ownership,
            onTap: () => onToggle(ownership.account.id),
          ),
      ],
    );
  }
}
