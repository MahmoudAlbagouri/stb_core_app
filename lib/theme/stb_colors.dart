import 'package:flutter/material.dart';

/// ألوان الهوية بالوضعين الفاتح والداكن.
///
/// المرجع: Design System «STB ERP» (https://claude.ai/artifact/KaUosqH4uSi4sNxgQ9TMVT)
/// والقيم مطابقة لـ `assets/scss/_themes.scss` في الويب — أي تغيير في الهوية
/// يبدأ هناك ثم يُنقل هنا. الهوية "أداة عمل هادئة": لون فعل واحد (أزرق STB)،
/// الفصل بخطوط 1px لا بظلال، بلا تدرجات ولا توهج. كل نص 4.5:1 على كل الأسطح
/// في الوضعين، وحدود الحقول 3:1. لا يكتب أي Widget لوناً ثابتاً، بل يقرأ من
/// `context.colors`.
///
/// الأسماء القديمة باقية لأن الشاشات تستخدمها: [surface] صار "الغائر" (رؤوس
/// القوائم والإجماليات)، و[surface2] سطح الكروت والحقول.
@immutable
class StbColors extends ThemeExtension<StbColors> {
  const StbColors({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.accent,
    required this.accentGlow,
    required this.brandSoft,
    required this.background,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.border,
    required this.borderLight,
    required this.lineStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.successSoft,
    required this.warningSoft,
    required this.dangerSoft,
    required this.onAccent,
    required this.focusRing,
    required this.scrim,
    required this.shadow,
    required this.strand,
    required this.strandLead,
  });

  /// أزرق STB: تعبئة الزر الأساسي والعنصر النشط. زر واحد بهذا اللون في الشاشة
  final Color primary;

  /// الزر الأساسي عند الضغط
  final Color primaryLight;
  final Color primaryDark;

  /// الروابط والنص المختار والأيقونة النشطة (`brand-text`)
  final Color accent;
  final Color accentGlow;

  /// خلفية العنصر المختار أو النشط، والنص فوقها [accent]
  final Color brandSoft;

  /// خلفية الصفحة (`--stb-dark` = canvas)
  final Color background;

  /// الغائر: رؤوس القوائم، صف الإجمالي، الحقل المعطّل
  final Color surface;

  /// الكروت والحقول والقوائم والنوافذ
  final Color surface2;

  /// الضغط والمرور
  final Color surface3;

  /// الخط الفاصل 1px: أداة الفصل الأساسية بدل الظل
  final Color border;
  final Color borderLight;

  /// حدود الحقول والأزرار الثانوية (3:1)
  final Color lineStrong;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  /// خلفيات شارات الحالة، والنص فوقها لون الحالة نفسه
  final Color successSoft;
  final Color warningSoft;
  final Color dangerSoft;

  /// النص فوق تعبئة [primary] أو [accent] أو لون حالة: أبيض في الفاتح، غامق في
  /// الداكن (هذه الألوان تفتح في الداكن فيضيع الأبيض فوقها)
  final Color onAccent;

  /// حلقة التركيز: 3:1 على كل الأسطح
  final Color focusRing;

  /// الخلفية المعتمة خلف النوافذ
  final Color scrim;

  /// ظل الطبقات الطافية فقط (القوائم، النوافذ)، لا الكروت
  final Color shadow;

  /// خطوط البيانات في الخلفية المتحركة (`StbStrands`)، والخط الأوضح بينها
  final Color strand;
  final Color strandLead;

  static const light = StbColors(
    primary: Color(0xFF0A4FA8),
    primaryLight: Color(0xFF083F88),
    primaryDark: Color(0xFF083F88),
    accent: Color(0xFF0A4FA8),
    accentGlow: Color(0xFF083F88),
    brandSoft: Color(0xFFE9F0FA),
    background: Color(0xFFF6F8FB),
    surface: Color(0xFFF3F6FA),
    surface2: Color(0xFFFFFFFF),
    surface3: Color(0xFFEDF2F8),
    border: Color(0xFFE3E9F1),
    borderLight: Color(0xFFCDD7E3),
    lineStrong: Color(0xFF7F8FA3),
    textPrimary: Color(0xFF0C1D33),
    textSecondary: Color(0xFF46596F),
    textMuted: Color(0xFF5A6C84),
    success: Color(0xFF0D7A4E),
    warning: Color(0xFF9A5800),
    danger: Color(0xFFC0312D),
    info: Color(0xFF0A4FA8),
    successSoft: Color(0xFFE7F4EE),
    warningSoft: Color(0xFFFCF1E2),
    dangerSoft: Color(0xFFFCECEA),
    onAccent: Color(0xFFFFFFFF),
    focusRing: Color(0xFF0A4FA8),
    scrim: Color(0x660C1D33),
    shadow: Color(0x1F0C1D33),
    strand: Color(0x260A4FA8),
    strandLead: Color(0x4D0A4FA8),
  );

  static const dark = StbColors(
    primary: Color(0xFF2A6AD3),
    primaryLight: Color(0xFF3A78DE),
    primaryDark: Color(0xFF2A6AD3),
    accent: Color(0xFF7EABF4),
    accentGlow: Color(0xFFA3C4F8),
    brandSoft: Color(0xFF14243B),
    background: Color(0xFF0B0D10),
    surface: Color(0xFF0E1013),
    surface2: Color(0xFF121519),
    surface3: Color(0xFF1A1E24),
    border: Color(0xFF23272E),
    borderLight: Color(0xFF343A44),
    lineStrong: Color(0xFF5D6676),
    textPrimary: Color(0xFFEEF1F5),
    textSecondary: Color(0xFFA7AFBB),
    textMuted: Color(0xFF858E9C),
    success: Color(0xFF45C98D),
    warning: Color(0xFFE9A23B),
    danger: Color(0xFFF07A72),
    info: Color(0xFF7EABF4),
    successSoft: Color(0xFF0F2419),
    warningSoft: Color(0xFF2A1E0C),
    dangerSoft: Color(0xFF2D1513),
    onAccent: Color(0xFF0B0D10),
    focusRing: Color(0xFF7EABF4),
    scrim: Color(0x99000000),
    shadow: Color(0x80000000),
    strand: Color(0x247EABF4),
    strandLead: Color(0x527EABF4),
  );

  /// كانت تدرجات؛ الهوية بلا تدرجات. الأسماء باقية لأن الشاشات تمررها إلى
  /// `gradient:`، فتُرسم لوناً مصمتاً.
  LinearGradient get gradientPrimary => _solid(primary);

  LinearGradient get gradientAccent => _solid(primary);

  /// كانت سطحاً زجاجياً شفافاً فوق الخلفية المتحركة: الآن سطح الكارت المعتم
  LinearGradient get gradientGlass => _solid(surface2);

  /// كانت الكحلي الثابت: الآن سطح الوضع الحالي
  LinearGradient get gradientNavy => _solid(surface2);

  static LinearGradient _solid(Color color) =>
      LinearGradient(colors: [color, color]);

  @override
  StbColors copyWith() => this;

  /// التبديل بين الوضعين فوري (`themeAnimationStyle: AnimationStyle.noAnimation`
  /// في التطبيق)، فلا يُستدعى هذا إطاراً بإطار؛ يبقى لأن ThemeExtension يطلبه.
  @override
  StbColors lerp(ThemeExtension<StbColors>? other, double t) {
    if (other is! StbColors) return this;
    return t < 0.5 ? this : other;
  }
}

extension StbColorsContext on BuildContext {
  StbColors get colors => Theme.of(this).extension<StbColors>()!;
}

/// خلفية ناعمة للون حالة، كما في شارات الويب وتنبيهاته. لون بلا نظير = الضغط.
extension StbSoftColors on StbColors {
  Color softOf(Color tone) {
    if (tone == success) return successSoft;
    if (tone == warning) return warningSoft;
    if (tone == danger) return dangerSoft;
    if (tone == accent || tone == info || tone == primary) return brandSoft;
    return surface3;
  }
}
