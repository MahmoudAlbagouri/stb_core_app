import 'package:flutter/widgets.dart';

import '../theme/stb_tokens.dart';

/// شبكة تأخذ ارتفاع محتواها. `GridView` هنا فخ: نسبته الثابتة تقص النص مع تكبير
/// خط الجهاز، ويضيف مسافة شريط الحالة لنفسه ما لم تُحدَّد له حشوة.
class StbGrid extends StatelessWidget {
  const StbGrid({
    required this.columns,
    required this.children,
    this.spacing = StbSpace.s2,
    super.key,
  });

  final int columns;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += columns) {
      if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
      rows.add(_row(start));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  Widget _row(int start) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < columns; i++) ...[
          if (i > 0) SizedBox(width: spacing),
          Expanded(
            child: start + i < children.length
                ? children[start + i]
                : const SizedBox.shrink(),
          ),
        ],
      ],
    ),
  );
}
