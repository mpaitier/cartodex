import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/secondary_card_style.dart';
import '../../../l10n/l10n.dart';
import '../../card_display/bloc/card_display_style_cubit.dart';
import '../../card_display/widgets/card_style_option.dart';
import '../../card_display/widgets/card_style_picker_dialog.dart';
import '../../card_display/widgets/card_style_preview.dart';
import '../../card_display/widgets/secondary_card_style_label.dart';

/// Ligne « Cartes sur un compte secondaire » : affiche le rendu actif
/// avec sa miniature ([CardStylePreview]), et ouvre
/// [CardStylePickerDialog], où chaque choix a aussi son aperçu. Le choix « carte grisée » n'est
/// proposé que si les cartes non débloquées affichent leur numéro
/// (voir `CardDisplayStyle.allows`) : sinon il reste visible, grisé,
/// avec une explication.
class SecondaryCardStyleTile extends StatelessWidget {
  const SecondaryCardStyleTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = context.select(
      (CardDisplayStyleCubit cubit) => cubit.state.secondaryOnly,
    );
    return ListTile(
      leading: const Icon(Icons.arrow_upward),
      title: Text(l10n.secondaryCardStyleTitle),
      subtitle: Text(current.label(l10n)),
      trailing: CardStylePreview.secondary(current, width: 32),
      onTap: () => _pickStyle(context),
    );
  }

  /// Le Cubit est lu avant l'attente, pour ne pas toucher au `context`
  /// après la fermeture de la popup.
  Future<void> _pickStyle(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<CardDisplayStyleCubit>();
    final displayStyle = cubit.state;
    final style = await CardStylePickerDialog.show<SecondaryCardStyle>(
      context,
      title: l10n.secondaryCardStyleTitle,
      current: displayStyle.secondaryOnly,
      options: [
        for (final value in SecondaryCardStyle.values)
          CardStyleOption(
            value: value,
            label: value.label(l10n),
            preview: CardStylePreview.secondary(value),
            enabled: displayStyle.allows(value),
            unavailableHint: l10n.secondaryCardStyleGrayscaleUnavailable,
          ),
      ],
    );
    if (style != null) await cubit.selectSecondaryOnly(style);
  }
}
