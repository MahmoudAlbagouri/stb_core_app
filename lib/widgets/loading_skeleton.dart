import 'package:flutter/material.dart';

import '../theme/stb_colors.dart';
import '../theme/stb_tokens.dart';

/// هيكل تحميل بلمعة تعبر الكروت، بدل مؤشر دوّار: لا تقفز الشاشة حين تصل البيانات.
class LoadingSkeleton extends StatefulWidget {
  const LoadingSkeleton({this.itemCount = 4, this.itemHeight = 84, super.key});

  final int itemCount;
  final double itemHeight;

  @override
  State<LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<LoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          colors: [colors.surface2, colors.surface3, colors.surface2],
          stops: const [0.3, 0.5, 0.7],
          begin: const Alignment(-1, -0.3),
          end: const Alignment(1, 0.3),
          transform: _Sweep(_controller.value),
        ).createShader(bounds),
        child: child,
      ),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(StbSpace.s4),
        itemCount: widget.itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: StbSpace.s3),
        itemBuilder: (_, _) => Container(
          height: widget.itemHeight,
          decoration: BoxDecoration(
            color: colors.surface2,
            borderRadius: StbRadius.card,
          ),
        ),
      ),
    );
  }
}

/// يحرّك التدرج عبر العرض كله من جهة إلى الأخرى.
class _Sweep extends GradientTransform {
  const _Sweep(this.progress);

  final double progress;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final travel = bounds.width * (progress * 2 - 1);
    final direction = textDirection == TextDirection.rtl ? -1 : 1;
    return Matrix4.translationValues(travel * direction, 0, 0);
  }
}
