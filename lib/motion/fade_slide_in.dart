import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/stb_tokens.dart';

/// دخول العنصر: يظهر وهو يصعد قليلاً، مرة واحدة عند ظهوره. كل حركة في التطبيق
/// تحترم "تقليل الحركة" من إعدادات الجهاز.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    required this.child,
    this.delay = Duration.zero,
    this.offset = 16,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final double offset;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.delay + StbMotion.slow,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMicroseconds / _controller.duration!.inMicroseconds,
      1,
      curve: StbMotion.emphasized,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    child: widget.child,
    builder: (context, child) => Opacity(
      opacity: _progress.value,
      child: Transform.translate(
        offset: Offset(0, widget.offset * (1 - _progress.value)),
        child: child,
      ),
    ),
  );
}

/// تتابع عناصر قائمة: أول عناصر الشاشة فقط، فما يظهر مع التمرير لا يتحرك.
Widget entrance(int index, Widget child) {
  const animatedItems = 8;
  if (index >= animatedItems) return child;
  return FadeSlideIn(delay: StbMotion.stagger * index, child: child);
}

/// تتابع أقسام شاشة ثابتة.
List<Widget> staggered(List<Widget> children) => [
  for (var i = 0; i < children.length; i++)
    FadeSlideIn(delay: StbMotion.stagger * math.min(i, 8), child: children[i]),
];
