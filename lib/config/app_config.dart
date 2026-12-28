/// إعدادات وقت البناء. تُمرَّر بـ `--dart-define-from-file=env/dev.json`.
abstract final class AppConfig {
  static const apiBase = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://erp.api.stblink.com',
  );

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 30);
}
