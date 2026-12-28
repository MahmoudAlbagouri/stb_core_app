import 'package:flutter/material.dart';

import '../theme/stb_colors.dart';
import '../theme/stb_tokens.dart';
import 'stb_tone.dart';

/// شارة الحالة (`badge` في الويب): نقطة وكلمة على خلفية خفيفة من لونها.
/// الكلمة إلزامية: اللون وحده لا يكفي. [pulse] كان نبضاً دائماً للنقطة؛ الهوية
/// بلا حركة دائمة، فالنقطة ثابتة دائماً.
class StbBadge extends StatelessWidget {
  const StbBadge({
    required this.label,
    required this.tone,
    this.pulse = false,
    super.key,
  });

  final String label;
  final StbTone tone;
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    final color = tone.resolve(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: StbSpace.s2, vertical: 3),
      decoration: BoxDecoration(
        color: context.colors.softOf(color),
        borderRadius: BorderRadius.circular(StbRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: StbSpace.s1),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
