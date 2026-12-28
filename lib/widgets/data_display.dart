import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../motion/count_up.dart';
import '../theme/stb_colors.dart';
import '../theme/stb_tokens.dart';
import 'stb_card.dart';
import 'stb_identity.dart';

/// عنوان قسم داخل صفحة، مع إجراء اختياري.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {this.action, super.key});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: StbSpace.s3),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        ?action,
      ],
    ),
  );
}

/// سطر "عنوان: قيمة".
class InfoRow extends StatelessWidget {
  const InfoRow({
    required this.label,
    required this.value,
    this.icon,
    this.valueColor,
    this.isEmphasized = false,
    super.key,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: StbSpace.s2),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: colors.textMuted),
            const SizedBox(width: StbSpace.s2),
          ],
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: StbSpace.s3),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style:
                  (isEmphasized ? textTheme.titleSmall : textTheme.labelLarge)
                      ?.copyWith(color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// رقم بارز بعنوانه (`StatTile` في الويب).
class StatTile extends StatelessWidget {
  const StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.count,
    this.onTap,
    super.key,
  });

  final String label;
  final String value;

  /// قيمة تعدّ إليها بدل `value` الثابت
  final int? count;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return StbCard(
      onTap: onTap,
      padding: const EdgeInsets.all(StbSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StbIconTile(icon: icon, color: color, size: 34),
          const SizedBox(height: StbSpace.s2),
          // ارتفاع ثابت: رقم طويل يُصغَّر ولا يغيّر ارتفاع الكارت عن جيرانه
          SizedBox(
            height: 28,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: count == null
                  ? Text(value, style: textTheme.titleMedium)
                  : CountUp(count!, style: textTheme.titleMedium),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// حلقة نسبة، وفي وسطها أي محتوى.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    required this.progress,
    required this.child,
    this.size = 96,
    this.strokeWidth = 8,
    super.key,
  });

  /// من 0 إلى 1
  final double progress;
  final Widget child;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress.clamp(0, 1)),
        duration: StbMotion.slow,
        curve: Curves.easeOut,
        builder: (context, value, inner) => CustomPaint(
          painter: _RingPainter(
            progress: value,
            strokeWidth: strokeWidth,
            track: colors.surface3,
            gradient: colors.gradientAccent,
            textDirection: Directionality.of(context),
          ),
          child: inner,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.track,
    required this.gradient,
    required this.textDirection,
  });

  final double progress;
  final double strokeWidth;
  final Color track;
  final Gradient gradient;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(strokeWidth / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(arcRect, 0, math.pi * 2, false, base..color = track);
    if (progress <= 0) return;
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      base..shader = gradient.createShader(rect, textDirection: textDirection),
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.track != track;
}
