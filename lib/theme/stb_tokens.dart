import 'package:flutter/widgets.dart';

/// المسافات (`$space-*` في الويب، بالبكسل).
abstract final class StbSpace {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s10 = 40;
  static const double s12 = 48;

  /// الهامش الجانبي لكل الصفحات
  static const page = EdgeInsets.symmetric(horizontal: s4);
}

/// الزوايا (`$radius-*`): صغيرة — 4 للشارات، 6 للأزرار والحقول، 8 للكروت.
abstract final class StbRadius {
  static const double sm = 4;
  static const double md = 6;
  static const double lg = 8;
  static const double xl = 10;

  /// حافة النافذة السفلية (bottom sheet) العليا وحدها
  static const double xxl = 14;

  static final BorderRadius card = BorderRadius.circular(lg);
  static final BorderRadius field = BorderRadius.circular(md);
  static const BorderRadius sheet = BorderRadius.vertical(
    top: Radius.circular(xxl),
  );
}

/// أحجام الخط (`$font-size-*`).
abstract final class StbFontSize {
  static const double xs = 12;
  static const double sm = 14;
  static const double base = 16;
  static const double lg = 18;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 30;
  static const double display = 36;
}

/// مدد الحركة (`$transition-*`).
abstract final class StbMotion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 180);
  static const slow = Duration(milliseconds: 300);

  /// عدّ الأرقام إلى قيمتها
  static const count = Duration(milliseconds: 600);

  /// الفارق بين عنصرين متتابعين
  static const stagger = Duration(milliseconds: 35);

  /// منحنى الحركة الأساسي: بداية سريعة ونهاية هادئة
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);

  /// يتجاوز هدفه قليلاً ثم يستقر
  static const Curve overshoot = Cubic(0.34, 1.56, 0.64, 1);
}
