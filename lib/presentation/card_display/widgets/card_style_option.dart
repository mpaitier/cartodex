import 'package:flutter/widgets.dart';

/// Un choix proposé par `CardStylePickerDialog` : la valeur renvoyée,
/// son libellé, un aperçu facultatif, et s'il peut être choisi.
///
/// Un choix indisponible reste visible mais grisé, avec
/// [unavailableHint] pour expliquer comment le débloquer, plutôt que de
/// disparaître sans explication.
class CardStyleOption<T> {
  const CardStyleOption({
    required this.value,
    required this.label,
    this.preview,
    this.enabled = true,
    this.unavailableHint,
  });

  final T value;
  final String label;

  /// Miniature affichée devant le libellé (voir `CardStylePreview`).
  final Widget? preview;

  final bool enabled;

  /// Explication affichée sous le libellé quand [enabled] est faux.
  final String? unavailableHint;
}
