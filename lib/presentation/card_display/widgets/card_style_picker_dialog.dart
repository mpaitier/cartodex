import 'package:flutter/material.dart';

import 'card_style_option.dart';

/// Popup de choix d'un style d'affichage des cartes, commune aux deux
/// réglages (cartes non possédées, cartes « secondaire seulement »).
///
/// Chaque choix peut montrer un aperçu devant son libellé. Le choix
/// actif est coché ; un choix indisponible est estompé (aperçu
/// compris), ne répond pas au tap et affiche son explication. Renvoie la valeur
/// choisie, `null` si la popup est fermée sans choix.
class CardStylePickerDialog<T> extends StatelessWidget {
  const CardStylePickerDialog({
    required this.title,
    required this.options,
    required this.current,
    super.key,
  });

  final String title;
  final List<CardStyleOption<T>> options;
  final T current;

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<CardStyleOption<T>> options,
    required T current,
  }) {
    return showDialog<T>(
      context: context,
      builder: (_) => CardStylePickerDialog<T>(
        title: title,
        options: options,
        current: current,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: Text(title),
      children: [
        for (final option in options)
          SimpleDialogOption(
            onPressed: option.enabled
                ? () => Navigator.of(context).pop(option.value)
                : null,
            child: _OptionRow(
              option: option,
              selected: option.value == current,
            ),
          ),
      ],
    );
  }
}

/// Ligne d'un choix : aperçu, libellé, coche si actif, explication si
/// indisponible.
class _OptionRow<T> extends StatelessWidget {
  const _OptionRow({required this.option, required this.selected});

  final CardStyleOption<T> option;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabledColor = option.enabled ? null : theme.disabledColor;
    final hint = option.unavailableHint;
    final preview = option.preview;
    return Row(
      children: [
        if (preview != null)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Opacity(
              opacity: option.enabled ? 1 : 0.4,
              child: preview,
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                option.label,
                style: TextStyle(color: disabledColor),
              ),
              if (!option.enabled && hint != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    hint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: disabledColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (selected) const Icon(Icons.check),
      ],
    );
  }
}
