import 'package:flutter/material.dart';

import '../motion/pressable.dart';
import '../theme/stb_colors.dart';
import '../theme/stb_tokens.dart';

/// الكارت الأساسي (`card` في الويب): سطح [StbColors.surface2] وخط 1px، بلا ظل
/// (الظل للطبقات الطافية فقط) وبلا زجاج.
class StbCard extends StatelessWidget {
  const StbCard({
    required this.child,
    this.padding = const EdgeInsets.all(StbSpace.s4),
    this.onTap,
    this.gradient,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// كارت بارز بتدرج الهوية بدل لون السطح.
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      enabled: onTap != null,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: StbRadius.card),
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              color: gradient == null ? colors.surface2 : null,
              gradient: gradient,
              borderRadius: StbRadius.card,
              border: Border.all(
                color: gradient == null ? colors.border : Colors.transparent,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: StbRadius.card,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
