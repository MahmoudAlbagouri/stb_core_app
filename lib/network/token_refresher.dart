import 'package:dio/dio.dart';

import '../session/auth_tokens.dart';
import '../session/session_manager.dart';
import 'access_sync.dart';

/// `rejected` وحدها تُخرج المستخدم: السيرفر قال صراحة إن الجلسة انتهت.
/// `unavailable` (انقطاع أو سيرفر يُعاد تشغيله) تُبقيه حيث هو بما كتبه.
enum RefreshOutcome { refreshed, rejected, unavailable }

/// تجديد واحد في اللحظة الواحدة: عشرة طلبات انتهى توكنها معاً تنتظر نفس
/// التجديد. يستخدم Dio مستقلاً بلا معترضات، حتى لا يدور على نفسه.
class TokenRefresher {
  TokenRefresher(this._session, this._dio);

  final SessionManager _session;
  final Dio _dio;

  Future<RefreshOutcome>? _inFlight;

  Future<RefreshOutcome> refresh() =>
      _inFlight ??= _run().whenComplete(() => _inFlight = null);

  Future<RefreshOutcome> _run() async {
    final refreshToken = _session.refreshToken;
    if (refreshToken == null) return RefreshOutcome.rejected;

    final Response<Object?> response;
    try {
      response = await _dio.post<Object?>(
        '/auth/refresh',
        options: Options(
          headers: {
            'Authorization': 'Bearer $refreshToken',
            // جلسة من نسخة أقدم تُرقّى للتوكن الخفيف بلا دخول جديد
            ...thinTokenHeaders,
          },
          validateStatus: (_) => true,
        ),
      );
    } on DioException {
      return RefreshOutcome.unavailable;
    }

    final status = response.statusCode ?? 0;
    // 401 توكن منتهٍ أو جلسة ملغاة، 403 الحساب أُوقف
    if (status == 401 || status == 403) {
      await _session.clear();
      return RefreshOutcome.rejected;
    }

    final tokens = AuthTokens.tryParse(response.data);
    if (status >= 400 || tokens == null) return RefreshOutcome.unavailable;

    await _session.establish(tokens);
    return RefreshOutcome.refreshed;
  }
}
