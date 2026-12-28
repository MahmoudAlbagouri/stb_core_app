import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'stb_tokens.dart';
import 'theme_cubit.dart';

/// تبديل الوضع الفاتح/الداكن ناعماً وبلا لاج — مكافئ View Transitions في الويب.
///
/// قبل أن تُرسم الشاشة بالوضع الجديد تُلتقط صورتها الحالية من الـ GPU
/// (`toImageSync`: بلا نسخ للمعالج)، ثم يُطبَّق الوضع فوراً (التطبيق يضبط
/// `themeAnimationStyle: AnimationStyle.noAnimation`، فلا يُعاد بناء الشجرة كلها
/// بثيم ممزوج في كل إطار)، وتتلاشى الصورة القديمة فوق الجديدة في
/// [StbMotion.base] — تعتيم طبقة واحدة. مع تقليل الحركة: تبديل فوري.
///
/// يوضع في `MaterialApp.builder` داخل نطاق [ThemeCubit].
class StbThemeCrossfade extends StatefulWidget {
  const StbThemeCrossfade({required this.child, super.key});

  final Widget child;

  @override
  State<StbThemeCrossfade> createState() => _StbThemeCrossfadeState();
}

class _StbThemeCrossfadeState extends State<StbThemeCrossfade>
    with SingleTickerProviderStateMixin {
  final _boundary = GlobalKey();

  // في initState لا late: شاشة تُغلق قبل أي تبديل كانت تُنشئه أول مرة داخل
  // dispose، فيبحث الـ ticker عن TickerMode في عنصر خرج من الشجرة
  late final AnimationController _fade;
  late final Animation<double> _opacity;
  ui.Image? _snapshot;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this, duration: StbMotion.base);
    _opacity = ReverseAnimation(
      CurvedAnimation(parent: _fade, curve: StbMotion.emphasized),
    );
  }

  /// يُستدعى عند إصدار الوضع الجديد وقبل إعادة البناء: الشاشة ما زالت بالقديم
  void _capture() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final render = _boundary.currentContext?.findRenderObject();
    if (render is! RenderRepaintBoundary) return;
    final ui.Image image;
    try {
      image = render.toImageSync(
        pixelRatio: MediaQuery.devicePixelRatioOf(context),
      );
    } catch (_) {
      // لم تُرسم الطبقة بعد: تبديل فوري بلا مزج
      return;
    }
    _release();
    setState(() => _snapshot = image);
    // يُستدعى عند الاكتمال أو الإلغاء (تبديل ثانٍ سريع)، ولا يحرر صورة أحدث
    _fade.forward(from: 0).whenCompleteOrCancel(() {
      if (mounted && identical(_snapshot, image)) setState(_release);
    });
  }

  void _release() {
    _snapshot?.dispose();
    _snapshot = null;
  }

  @override
  void dispose() {
    _fade.dispose();
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return BlocListener<ThemeCubit, ThemeMode>(
      listener: (_, _) => _capture(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(key: _boundary, child: widget.child),
          if (snapshot != null)
            Positioned.fill(
              child: IgnorePointer(
                child: FadeTransition(
                  opacity: _opacity,
                  child: RawImage(image: snapshot, fit: BoxFit.fill),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
