import 'package:flutter/material.dart';

import '../motion/pressable.dart';
import '../theme/stb_colors.dart';
import '../theme/stb_tokens.dart';

enum StbButtonVariant { primary, accent, secondary, ghost, success, danger }

/// زر الهوية (`.btn` في الويب) بكل أشكاله، ويعرض مؤشراً أثناء الإرسال.
class StbButton extends StatelessWidget {
  const StbButton({
    required this.label,
    required this.onPressed,
    this.variant = StbButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isExpanded = true,
    this.shine = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final StbButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isExpanded;

  /// كان بريقاً يعبر الزر بلا توقف؛ الهوية بلا حركة دائمة، فلا أثر له الآن.
  /// باقٍ حتى لا تتغير الشاشات التي تمرره.
  final bool shine;

  @override
  Widget build(BuildContext context) {
    final style = _ButtonStyle.of(context, variant);
    final enabled = onPressed != null && !isLoading;

    final content = Row(
      mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: style.foreground,
            ),
          )
        else ...[
          if (icon != null) ...[
            Icon(icon, size: 18, color: style.foreground),
            const SizedBox(width: StbSpace.s2),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: style.foreground),
            ),
          ),
        ],
      ],
    );

    return AnimatedOpacity(
      duration: StbMotion.fast,
      opacity: enabled || isLoading ? 1 : 0.5,
      child: Pressable(
        enabled: enabled,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              color: style.background,
              borderRadius: StbRadius.field,
              border: style.border == null
                  ? null
                  : Border.all(color: style.border!),
            ),
            child: InkWell(
              onTap: enabled ? onPressed : null,
              borderRadius: StbRadius.field,
              child: Stack(
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: StbSpace.s4,
                        vertical: StbSpace.s2,
                      ),
                      child: content,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ButtonStyle {
  const _ButtonStyle({required this.foreground, this.background, this.border});

  factory _ButtonStyle.of(BuildContext context, StbButtonVariant variant) {
    final colors = context.colors;
    _ButtonStyle tone(Color color) => _ButtonStyle(
      foreground: color,
      background: colors.softOf(color),
      border: color.withValues(alpha: 0.35),
    );

    return switch (variant) {
      // لون الفعل الوحيد: زر primary واحد في الشاشة، وaccent مرادفه
      StbButtonVariant.primary || StbButtonVariant.accent => _ButtonStyle(
        foreground: Colors.white,
        background: colors.primary,
      ),
      StbButtonVariant.secondary => _ButtonStyle(
        foreground: colors.textPrimary,
        background: colors.surface2,
        border: colors.lineStrong,
      ),
      StbButtonVariant.ghost => _ButtonStyle(
        foreground: colors.textSecondary,
        background: Colors.transparent,
      ),
      StbButtonVariant.success => tone(colors.success),
      StbButtonVariant.danger => tone(colors.danger),
    };
  }

  final Color foreground;
  final Color? background;
  final Color? border;
}
