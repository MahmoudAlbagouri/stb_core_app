import 'package:flutter/material.dart';

import '../theme/stb_tokens.dart';

/// انتقال صفحات أندرويد: تظهر الصفحة وهي تنزلق قليلاً من جهة القراءة. على iOS
/// يبقى انتقال النظام، لأن السحب للرجوع جزء منه.
class StbPageTransitionsBuilder extends PageTransitionsBuilder {
  const StbPageTransitionsBuilder();

  static const _shift = 0.06;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final slide = Tween(
      begin: Offset(isRtl ? -_shift : _shift, 0),
      end: Offset.zero,
    ).chain(CurveTween(curve: StbMotion.emphasized));

    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
      child: SlideTransition(position: animation.drive(slide), child: child),
    );
  }
}
