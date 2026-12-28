import 'package:flutter/widgets.dart';

import '../theme/stb_colors.dart';

/// اللون الدلالي لأي حالة في النظام.
enum StbTone { neutral, accent, info, success, warning, danger }

extension StbToneColor on StbTone {
  Color resolve(BuildContext context) {
    final colors = context.colors;
    return switch (this) {
      StbTone.neutral => colors.textSecondary,
      StbTone.accent => colors.accent,
      StbTone.info => colors.info,
      StbTone.success => colors.success,
      StbTone.warning => colors.warning,
      StbTone.danger => colors.danger,
    };
  }
}
