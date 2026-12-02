import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../bloc/owner_cards_scope.dart';
import 'filter_chip_wrap.dart';

/// Barre à sélection unique d'un set ouvert depuis le profil d'un
/// compte secondaire : seulement les cartes que ce compte a en plus du
/// compte principal (défaut), ou toutes ses cartes.
class OwnerCardsScopeBar extends StatelessWidget {
  const OwnerCardsScopeBar({
    required this.selectedScope,
    required this.onScopeSelected,
    super.key,
  });

  final OwnerCardsScope selectedScope;
  final ValueChanged<OwnerCardsScope> onScopeSelected;

  @override
  Widget build(BuildContext context) {
    const scopes = OwnerCardsScope.values;
    return FilterChipWrap(
      itemCount: scopes.length,
      itemBuilder: (context, index) {
        final scope = scopes[index];
        return ChoiceChip(
          label: Text(_labelFor(context.l10n, scope)),
          selected: scope == selectedScope,
          showCheckmark: false,
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          visualDensity: VisualDensity.compact,
          onSelected: (_) => onScopeSelected(scope),
        );
      },
    );
  }

  static String _labelFor(AppLocalizations l10n, OwnerCardsScope scope) {
    switch (scope) {
      case OwnerCardsScope.extras:
        return l10n.ownerCardsScopeExtras;
      case OwnerCardsScope.all:
        return l10n.ownerCardsScopeAll;
    }
  }
}
