import 'package:flutter/material.dart';

import '../../../core/widgets/unique_cards_icon.dart';
import '../../../l10n/l10n.dart';
import '../bloc/sharing_filter.dart';
import 'filter_chip_wrap.dart';

/// Barre de filtre par partage, à sélection unique, pour les cartes
/// d'un compte précis : toutes, seulement celles qu'il est le seul à
/// posséder ("Uniques"), ou seulement celles qu'un autre compte a aussi
/// ("Partagées").
///
/// Les deux puces donnent leur nombre ([uniqueCount], [sharedCount]),
/// qu'elles soient sélectionnées ou non : on sait combien il y en a
/// avant même de filtrer.
///
/// Utilisée à deux endroits du panneau de filtres : sous le sous-filtre
/// par compte secondaire, et dans la rubrique « Cartes de … » d'un set
/// ouvert depuis le profil d'un compte.
class SharingFilterBar extends StatelessWidget {
  const SharingFilterBar({
    required this.selectedFilter,
    required this.uniqueCount,
    required this.sharedCount,
    required this.onFilterSelected,
    super.key,
  });

  final SharingFilter selectedFilter;
  final int uniqueCount;
  final int sharedCount;
  final ValueChanged<SharingFilter> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    const filters = SharingFilter.values;
    return FilterChipWrap(
      itemCount: filters.length,
      itemBuilder: (context, index) {
        final filter = filters[index];
        final chip = ChoiceChip(
          avatar: _avatarFor(filter),
          label: Text(_labelFor(context.l10n, filter)),
          selected: filter == selectedFilter,
          showCheckmark: false,
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          visualDensity: VisualDensity.compact,
          onSelected: (_) => onFilterSelected(filter),
        );
        final tooltip = _tooltipFor(context.l10n, filter);
        return tooltip == null ? chip : Tooltip(message: tooltip, child: chip);
      },
    );
  }

  String _labelFor(AppLocalizations l10n, SharingFilter filter) {
    switch (filter) {
      case SharingFilter.all:
        return l10n.commonAllFeminine;
      case SharingFilter.unique:
        return l10n.uniqueCardsFilter(uniqueCount);
      case SharingFilter.shared:
        return l10n.sharedCardsFilter(sharedCount);
    }
  }

  static String? _tooltipFor(AppLocalizations l10n, SharingFilter filter) {
    switch (filter) {
      case SharingFilter.all:
        return null;
      case SharingFilter.unique:
        return l10n.uniqueCardsTooltip;
      case SharingFilter.shared:
        return l10n.sharedCardsTooltip;
    }
  }

  /// `null` pour "Toutes" : pas d'icône, la puce ne trie rien.
  static Widget? _avatarFor(SharingFilter filter) {
    switch (filter) {
      case SharingFilter.all:
        return null;
      case SharingFilter.unique:
        return const UniqueCardsIcon(size: 18);
      case SharingFilter.shared:
        return const Icon(Icons.people_alt_outlined, size: 18);
    }
  }
}
