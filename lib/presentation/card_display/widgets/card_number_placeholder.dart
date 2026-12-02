import 'package:flutter/material.dart';

/// Le numéro d'une carte affiché en grand à la place de son
/// illustration : quand l'image ne charge pas, qu'aucune URL n'est
/// connue, ou que le réglage demande le numéro pour les cartes non
/// possédées (voir `UnownedCardStyle.number`).
///
/// Le fond est plus marqué et le numéro plus lisible quand la carte est
/// possédée. Le texte rétrécit s'il ne tient pas (aperçu des
/// paramètres, grille dense), sans jamais grossir.
///
/// Partagé par la grille d'un set (`CardGridItem`) et l'aperçu des
/// paramètres (`CardStylePreview`).
class CardNumberPlaceholder extends StatelessWidget {
  const CardNumberPlaceholder({
    required this.owned,
    required this.number,
    super.key,
  });

  final bool owned;

  /// Numéro déjà mis en forme (ex: "086").
  final String number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: owned ? Colors.black12 : Colors.black.withValues(alpha: 0.04),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              number,
              style: theme.textTheme.titleLarge?.copyWith(
                color: owned ? null : theme.disabledColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
