import 'package:decimal/decimal.dart';
import 'package:flutter/widgets.dart';

import '../format/company_format.dart';
import '../theme/stb_tokens.dart';

/// رقم صحيح يعدّ من الصفر إلى قيمته.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {this.style, this.suffix = '', super.key});

  final int value;
  final TextStyle? style;
  final String suffix;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.toDouble()),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : StbMotion.count,
    curve: StbMotion.emphasized,
    builder: (_, current, _) => Text('${current.round()}$suffix', style: style),
  );
}

/// مبلغ يعدّ إلى قيمته. آخر إطار يعرض القيمة الدقيقة، لا ناتج التقريب.
class CountUpMoney extends StatelessWidget {
  const CountUpMoney(this.value, {this.style, super.key});

  final Decimal value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : StbMotion.count,
      curve: StbMotion.emphasized,
      builder: (_, progress, _) {
        final shown = progress >= 1
            ? value
            : value * Decimal.parse(progress.toStringAsFixed(3));
        return Text(fmt.money(shown), style: style);
      },
    );
  }
}
