import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// اختيار الوضع الداكن أو الفاتح، محفوظ على الجهاز. الافتراضي فاتح مثل الويب
/// (يوم عمل كامل)، والداكن اختيار. التبديل نفسه مزج بين صورتي الشاشة
/// (`StbThemeCrossfade`) لا تحريك ألوان كل عنصر.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._preferences) : super(_read(_preferences));

  static const _key = 'stb_theme';

  final SharedPreferences _preferences;

  static ThemeMode _read(SharedPreferences preferences) =>
      preferences.getString(_key) == 'dark' ? ThemeMode.dark : ThemeMode.light;

  bool get isDark => state == ThemeMode.dark;

  Future<void> toggle() async {
    final next = isDark ? ThemeMode.light : ThemeMode.dark;
    emit(next);
    await _preferences.setString(
      _key,
      next == ThemeMode.light ? 'light' : 'dark',
    );
  }
}
