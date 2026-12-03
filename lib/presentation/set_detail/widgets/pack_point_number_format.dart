import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';

/// Format des nombres de points et de boosters affichés par
/// `PackPointCostBanner` et `PackPointCostDialog`, avec le séparateur
/// de milliers de la langue de l'app ("12 450" en français, "12,450"
/// en anglais).
NumberFormat packPointNumberFormat(BuildContext context) =>
    NumberFormat.decimalPattern(context.l10n.localeName);
