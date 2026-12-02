import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/unowned_card_style.dart';
import '../../../l10n/l10n.dart';
import '../../card_display/bloc/card_display_style_cubit.dart';
import '../../card_display/widgets/card_style_option.dart';
import '../../card_display/widgets/card_style_picker_dialog.dart';
import '../../card_display/widgets/card_style_preview.dart';
import '../../card_display/widgets/unowned_card_style_label.dart';

/// Ligne « Cartes non débloquées » : affiche le rendu actif (carte
/// grisée ou numéro) avec sa miniature ([CardStylePreview]), et ouvre
/// [CardStylePickerDialog], où chaque choix a aussi son aperçu. Passe par
/// [CardDisplayStyleCubit], fourni à la racine : le changement
/// s'applique tout de suite à toutes les grilles et il est mémorisé.
class UnownedCardStyleTile extends StatelessWidget {
  const UnownedCardStyleTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = context.select(
      (CardDisplayStyleCubit cubit) => cubit.state.unowned,
    );
    return ListTile(
      leading: const Icon(Icons.lock_outline),
      title: Text(l10n.unownedCardStyleTitle),
      subtitle: Text(current.label(l10n)),
      trailing: CardStylePreview.unowned(current, width: 32),
      onTap: () => _pickStyle(context),
    );
  }

  /// Le Cubit est lu avant l'attente, pour ne pas toucher au `context`
  /// après la fermeture de la popup.
  Future<void> _pickStyle(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<CardDisplayStyleCubit>();
    final style = await CardStylePickerDialog.show<UnownedCardStyle>(
      context,
      title: l10n.unownedCardStyleTitle,
      current: cubit.state.unowned,
      options: [
        for (final value in UnownedCardStyle.values)
          CardStyleOption(
            value: value,
            label: value.label(l10n),
            preview: CardStylePreview.unowned(value),
          ),
      ],
    );
    if (style != null) await cubit.selectUnowned(style);
  }
}
