import 'package:flutter/widgets.dart';

import '../theme/stb_tokens.dart';

/// يصغر العنصر قليلاً تحت الإصبع، فيبدو الضغط ملموساً. يستمع للمؤشر مباشرة ولا
/// يأخذ الضغطة من `InkWell` تحته.
class Pressable extends StatefulWidget {
  const Pressable({required this.child, this.enabled = true, super.key});

  final Widget child;
  final bool enabled;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  static const _pressedScale = 0.97;

  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (widget.enabled && pressed != _pressed) {
      setState(() => _pressed = pressed);
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _setPressed(true),
    onPointerUp: (_) => _setPressed(false),
    onPointerCancel: (_) => _setPressed(false),
    child: AnimatedScale(
      scale: _pressed ? _pressedScale : 1,
      duration: StbMotion.fast,
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}
