import 'package:flutter/widgets.dart';

import '../theme/stb_colors.dart';

/// خلفية الصفحات: لون الصفحة الثابت (`canvas`)، والصفحات شفافة فوقها.
///
/// كانت مشهداً متحركاً (هالات، حلقات، نجوم، دوائر صاعدة) يُرسم كل إطار خلف
/// كل الصفحات، فلا يتوقف التطبيق عن الرسم أبداً (271 إطاراً في 4 ثوانٍ والشاشة
/// واقفة، قياس 2026-11-24). الحركة الآن [StbStrands] في شاشات الدخول ورأس
/// الرئيسية وحدها، وتُوضع هناك صراحة.
class StbBackground extends StatelessWidget {
  const StbBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.colors.background, child: child);
}
