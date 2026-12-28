import '../utils/json.dart';

class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  /// يقرأ التوكنين من جسم الرد (بالغلاف الموحّد أو بدونه)؛ `null` لرد ناقص.
  static AuthTokens? tryParse(Object? body) {
    if (body is! Map) return null;
    final map = body.cast<String, dynamic>();
    final data = map.mapOrNull('data') ?? map;
    final access = data.strOrNull('accessToken');
    final refresh = data.strOrNull('refreshToken');
    if (access == null || refresh == null) return null;
    return AuthTokens(accessToken: access, refreshToken: refresh);
  }
}
