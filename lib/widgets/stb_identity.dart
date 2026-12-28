import 'package:flutter/material.dart';

import '../theme/stb_colors.dart';

/// شعار STB.
class StbLogo extends StatelessWidget {
  const StbLogo({this.size = 96, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/logo.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    semanticLabel: 'STB',
  );
}

/// صورة المستخدم، أو أول حرفين من اسمه إن لم تكن له صورة (أو تعذّر تحميلها)،
/// وحولها حلقة ثابتة إن طُلبت [ring].
class StbAvatar extends StatelessWidget {
  const StbAvatar({
    required this.name,
    this.size = 48,
    this.ring = false,
    this.imageUrl,
    super.key,
  });

  final String name;
  final double size;
  final bool ring;

  /// رابط الصورة الموقَّع (يصلح ساعة)
  final String? imageUrl;

  /// أول حرف من أول كلمتين، و«العتيبي» حرفها العين لا الألف.
  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (name.trim().isEmpty) return 'S';
    return parts
        .take(2)
        .map((part) {
          final letters = part.characters;
          return part.startsWith('ال') && letters.length > 3
              ? letters.elementAt(2)
              : letters.first;
        })
        .join(' ');
  }

  BorderRadius get _radius => BorderRadius.circular(size / 2);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final url = imageUrl;
    final initials = Center(
      child: Text(
        _initials,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: colors.accent,
          fontSize: size * 0.3,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    final avatar = Container(
      width: size,
      height: size,
      clipBehavior: url == null ? Clip.none : Clip.antiAlias,
      decoration: BoxDecoration(color: colors.brandSoft, borderRadius: _radius),
      child: url == null
          ? initials
          : Image.network(
              url,
              fit: BoxFit.cover,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              errorBuilder: (_, _, _) => initials,
              frameBuilder: (_, child, frame, _) =>
                  frame == null ? initials : child,
            ),
    );
    if (!ring) return avatar;

    const gap = 3.0;
    return Stack(
      alignment: Alignment.center,
      children: [
        // إطار ثابت بخط الحد (كان تدرجاً يدور بلا توقف)
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size / 2 + gap),
              border: Border.all(color: colors.borderLight, width: 1.5),
            ),
          ),
        ),
        Padding(padding: const EdgeInsets.all(gap), child: avatar),
      ],
    );
  }
}

/// أيقونة بلونها داخل مساحة ثابتة، تتكرر في الكروت والقوائم. كانت مربعاً
/// ملوناً؛ الهوية بلا "أيقونة داخل مربع ملون"، فالمساحة شفافة واللون للأيقونة.
class StbIconTile extends StatelessWidget {
  const StbIconTile({
    required this.icon,
    required this.color,
    this.size = 40,
    super.key,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    child: Icon(icon, size: size * 0.5, color: color),
  );
}
