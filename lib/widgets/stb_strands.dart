import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/stb_colors.dart';

/// خطوط البيانات (مكوّن Backdrop في Design System «STB ERP»، و`StbBackdrop` في
/// الويب): منحنيات 1px تنساب ببطء من اليمين لليسار، وعلى خط واحد أوضح نبضة.
/// زخرفة لا تحمل معلومة، لشاشات الدخول ورأس الرئيسية فقط — لا لشاشات العمل
/// (الكاشير، القوائم).
///
/// الأداء: كل خط موجة دورية تُرسم **مرة واحدة** داخل [RepaintBoundary]، والحركة
/// إزاحة [Transform] فقط فلا يُعاد رسم المسار — يتغير موضع طبقته في التركيب.
/// التحديث 30 مرة في الثانية لا كل إطار شاشة، ويقف حين تختفي الصفحة
/// ([TickerMode]) أو يذهب التطبيق للخلفية، وثابت مع تقليل الحركة.
class StbStrands extends StatefulWidget {
  const StbStrands({
    this.count = 6,
    this.strength = 1,
    this.withLead = true,
    this.from = 0.14,
    this.to = 0.89,
    super.key,
  });

  /// عدد الخطوط
  final int count;

  /// شدة اللون من 0 إلى 1 (خلف نص: أخف)
  final double strength;

  /// الخط الأوضح وعليه النبضة
  final bool withLead;

  /// النطاق الرأسي للخطوط كنسبة من الارتفاع: خلف رأس فيه نص تُبعد عنه
  final double from;
  final double to;

  @override
  State<StbStrands> createState() => _StbStrandsState();
}

class _StbStrandsState extends State<StbStrands> {
  static const _period = 360.0; // px: كل موجة تتكرر كل دورة، فالانسياب بلا قفزة
  static const _frame = Duration(milliseconds: 33);

  final _seconds = ValueNotifier<double>(0);
  final _clock = Stopwatch();
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;
  bool _visible = true;
  bool _foreground = true;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _foreground = state == AppLifecycleState.resumed;
        _sync();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.of(context);
    _still = MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  void _sync() {
    final run = _visible && _foreground && !_still;
    if (run && _timer == null) {
      _clock.start();
      _timer = Timer.periodic(_frame, (_) {
        _seconds.value = _clock.elapsedMilliseconds / 1000;
      });
    } else if (!run && _timer != null) {
      _timer!.cancel();
      _timer = null;
      _clock.stop();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IgnorePointer(
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final strands = List.generate(
              widget.count,
              (i) => _Strand(
                i,
                y: widget.count == 1
                    ? (widget.from + widget.to) / 2
                    : widget.from +
                          i * (widget.to - widget.from) / (widget.count - 1),
                lead: widget.withLead && i == _Strand.leadIndex,
              ),
            );
            return Stack(
              children: [
                for (final s in strands)
                  Positioned(
                    top: s.y * height - s.height / 2,
                    left: 0,
                    child: ValueListenableBuilder<double>(
                      valueListenable: _seconds,
                      // الإزاحة وحدها كل تحديث؛ الخط نفسه child ثابت لا يُبنى ولا يُرسم
                      builder: (_, t, line) => Transform.translate(
                        offset: Offset(
                          -((t * s.speed) % _period),
                          s.bob * math.sin(t * s.bobRate + s.phase),
                        ),
                        child: line,
                      ),
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: Size(width + _period, s.height),
                          painter: _StrandPainter(
                            strand: s,
                            color: (s.lead ? colors.strandLead : colors.strand)
                                .withValues(
                                  alpha:
                                      (s.lead
                                              ? colors.strandLead
                                              : colors.strand)
                                          .a *
                                      widget.strength,
                                ),
                            period: _period,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// خط واحد: موجتان جيبيتان دوريتان كل [_StbStrandsState._period]
class _Strand {
  _Strand(int i, {required this.y, required this.lead})
    : a1 = 8.0 + (i * 5) % 12,
      a2 = 3.0 + (i * 3) % 6,
      k2 = 2 + i % 2,
      phase = i * 1.7,
      speed = lead ? 24 : 6 + (i % 3) * 2.5,
      bob = 2.0 + (i % 3),
      bobRate = 0.25 + (i % 4) * 0.07;

  static const leadIndex = 2;

  final double y;
  final double a1;
  final double a2;
  final int k2;
  final double phase;

  /// px في الثانية
  final double speed;
  final double bob;
  final double bobRate;

  /// الخط الأوضح وعليه النبضة
  final bool lead;

  double get height => 2 * (a1 + a2) + 8;

  double at(double x, double period, double mid) =>
      mid +
      a1 * math.sin(2 * math.pi * x / period + phase) +
      a2 * math.sin(2 * math.pi * k2 * x / period + phase * 1.3);
}

class _StrandPainter extends CustomPainter {
  _StrandPainter({
    required this.strand,
    required this.color,
    required this.period,
  });

  final _Strand strand;
  final Color color;
  final double period;

  static const _step = 6.0;
  static const _pulse = 70.0;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final path = Path()..moveTo(0, strand.at(0, period, mid));
    for (var x = _step; x <= size.width + _step; x += _step) {
      path.lineTo(x, strand.at(x, period, mid));
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color,
    );
    if (!strand.lead) return;
    // النبضة مرسومة في الخط نفسه مرة كل دورة، فتنساب معه بلا حساب لكل إطار:
    // رأس بنقطة وذيل يتلاشى خلفه (يمينه، لأن الانسياب لليسار)
    for (var head = period * 0.4; head < size.width; head += period) {
      final tail = Path()..moveTo(head, strand.at(head, period, mid));
      for (var x = head + 3; x <= head + _pulse; x += 3) {
        tail.lineTo(x, strand.at(x, period, mid));
      }
      canvas
        ..drawPath(
          tail,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..shader = LinearGradient(
              colors: [color, color.withValues(alpha: 0)],
            ).createShader(Rect.fromLTWH(head, 0, _pulse, size.height)),
        )
        ..drawCircle(
          Offset(head, strand.at(head, period, mid)),
          2.5,
          Paint()..color = color,
        );
    }
  }

  @override
  bool shouldRepaint(_StrandPainter old) =>
      old.color != color || old.period != period || old.strand.y != strand.y;
}
