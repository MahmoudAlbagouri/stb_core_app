import 'package:flutter/widgets.dart';

/// حلقة رفيعة ثابتة حول [child] (شعار، زر البصمة، الحالة الفارغة).
///
/// كانت حلقة متقطعة تدور وعليها نقطة مضيئة تسير بلا توقف (`stb-orbit` القديمة
/// في الويب): إطار يُرسم كل 16ms على كل شاشة فيها شعار أو حالة فارغة. الهوية
/// الآن بلا حركة دائمة، فالحلقة خط 1px ساكن. المعاملات الخاصة بالحركة
/// ([period] و[reverse] و[dotSize]) باقية حتى لا تتغير الشاشات التي تمررها.
class OrbitRing extends StatelessWidget {
  const OrbitRing({
    required this.size,
    required this.color,
    this.child,
    this.period = const Duration(seconds: 14),
    this.reverse = false,
    this.dotSize = 6,
    this.strokeWidth = 1,
    super.key,
  });

  final double size;
  final Color color;
  final Widget? child;
  final Duration period;
  final bool reverse;
  final double dotSize;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: color.a * 0.35),
          width: strokeWidth,
        ),
      ),
      child: Center(child: child),
    ),
  );
}
