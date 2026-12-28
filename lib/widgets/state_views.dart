import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../error/app_failure.dart';
import '../motion/orbit_ring.dart';
import '../theme/stb_colors.dart';
import '../theme/stb_tokens.dart';
import 'stb_button.dart';
import 'stb_identity.dart';

/// رسالة وسط الشاشة: أساس الحالة الفارغة وحالة الخطأ.
class MessageView extends StatelessWidget {
  const MessageView({
    required this.icon,
    required this.title,
    this.subtitle,
    this.color,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(StbSpace.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OrbitRing(
              size: 116,
              color: (color ?? colors.accent).withValues(alpha: 0.8),
              period: const Duration(seconds: 18),
              dotSize: 5,
              child: StbIconTile(
                icon: icon,
                color: color ?? colors.textSecondary,
                size: 64,
              ),
            ),
            const SizedBox(height: StbSpace.s4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleSmall,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: StbSpace.s1),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: StbSpace.s5),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    required this.title,
    this.subtitle,
    this.icon = LucideIcons.inbox,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      MessageView(icon: icon, title: title, subtitle: subtitle);
}

class ErrorView extends StatelessWidget {
  const ErrorView({required this.failure, required this.onRetry, super.key});

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: failure is NetworkFailure
        ? LucideIcons.wifiOff
        : LucideIcons.triangleAlert,
    title: 'تعذر تحميل البيانات',
    subtitle: failure.message,
    color: context.colors.warning,
    action: StbButton(
      label: 'إعادة المحاولة',
      icon: LucideIcons.refreshCw,
      variant: StbButtonVariant.secondary,
      isExpanded: false,
      onPressed: onRetry,
    ),
  );
}
