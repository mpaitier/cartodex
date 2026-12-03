import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n.dart';
import '../../pack_point_cost/bloc/pack_point_cost_visibility_cubit.dart';

/// Ligne « Coût en points de booster » : un toggle qui affiche ou
/// masque le bandeau du détail d'un set (`PackPointCostBanner`). Passe
/// par [PackPointCostVisibilityCubit], fourni à la racine : le
/// changement s'applique tout de suite et il est mémorisé.
class PackPointCostTile extends StatelessWidget {
  const PackPointCostTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final visible = context.watch<PackPointCostVisibilityCubit>().state;
    return SwitchListTile(
      secondary: const Icon(Icons.storefront_outlined),
      title: Text(l10n.packPointCostSettingTitle),
      subtitle: Text(l10n.packPointCostSettingSubtitle),
      value: visible,
      onChanged: (value) =>
          context.read<PackPointCostVisibilityCubit>().setVisible(value),
    );
  }
}
