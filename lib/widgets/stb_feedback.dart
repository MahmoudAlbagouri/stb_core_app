import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../network/connectivity_cubit.dart';
import '../theme/stb_colors.dart';
import '../theme/stb_tokens.dart';
import 'stb_button.dart';
import 'stb_tone.dart';

extension StbToast on BuildContext {
  void showSuccess(String message) =>
      _show(message, StbTone.success, LucideIcons.circleCheck);

  void showError(String message) =>
      _show(message, StbTone.danger, LucideIcons.circleX);

  void _show(String message, StbTone tone, IconData icon) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, size: 18, color: tone.resolve(this)),
              const SizedBox(width: StbSpace.s2),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }
}

/// نافذة تأكيد سفلية. تعيد `true` عند التأكيد.
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  StbButtonVariant confirmVariant = StbButtonVariant.primary,
}) async {
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    builder: (sheetContext) {
      final textTheme = Theme.of(sheetContext).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            StbSpace.s4,
            0,
            StbSpace.s4,
            StbSpace.s4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: textTheme.titleMedium),
              const SizedBox(height: StbSpace.s2),
              Text(message, style: textTheme.bodyMedium),
              const SizedBox(height: StbSpace.s5),
              Row(
                children: [
                  Expanded(
                    child: StbButton(
                      label: 'إلغاء',
                      variant: StbButtonVariant.ghost,
                      onPressed: () => Navigator.pop(sheetContext, false),
                    ),
                  ),
                  const SizedBox(width: StbSpace.s3),
                  Expanded(
                    child: StbButton(
                      label: confirmLabel,
                      variant: confirmVariant,
                      onPressed: () => Navigator.pop(sheetContext, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return confirmed ?? false;
}

/// شريط "لا يوجد اتصال" أعلى الصفحة.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return BlocBuilder<ConnectivityCubit, bool>(
      builder: (context, isOnline) => AnimatedSize(
        duration: StbMotion.base,
        child: isOnline
            ? const SizedBox(width: double.infinity)
            : Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: StbSpace.s1),
                color: colors.warningSoft,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.wifiOff, size: 14, color: colors.warning),
                    const SizedBox(width: StbSpace.s2),
                    Text(
                      'لا يوجد اتصال بالإنترنت',
                      style: Theme.of(
                        context,
                      ).textTheme.labelMedium?.copyWith(color: colors.warning),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
