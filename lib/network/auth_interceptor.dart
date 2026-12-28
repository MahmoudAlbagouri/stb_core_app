import 'package:dio/dio.dart';

import '../error/app_failure.dart';
import '../session/session_manager.dart';
import 'api_client.dart';
import 'token_refresher.dart';

/// ترويسة بصمة الصلاحيات في كل رد بجلسة (انظر `AccessSync`).
const accessVersionHeader = 'x-access-version';

/// يضيف التوكن لكل طلب، وعند 401 يجدّد الجلسة مرة واحدة ويعيد الطلب.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._session, this._refresher, this._dio);

  static const _retriedKey = 'stb_retried';

  final SessionManager _session;
  final TokenRefresher _refresher;
  final Dio _dio;

  bool _usesAuth(RequestOptions options) =>
      options.extra[authExtraKey] != false;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _session.accessToken;
    if (_usesAuth(options) && token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  /// كل رد بجلسة يحمل بصمة صلاحيات صاحبه: إن تغيّرت (غيّر المدير دوره، أو
  /// بدأ تفويض) يجلب `AccessSync` لقطة جديدة بلا خروج ولا انتظار.
  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (_usesAuth(response.requestOptions)) {
      _session.noteAccessVersion(response.headers.value(accessVersionHeader));
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final retried = options.extra[_retriedKey] == true;
    if (err.response?.statusCode != 401 || !_usesAuth(options) || retried) {
      handler.next(err);
      return;
    }

    switch (await _refresher.refresh()) {
      case RefreshOutcome.refreshed:
        options.extra[_retriedKey] = true;
        options.headers['Authorization'] = 'Bearer ${_session.accessToken}';
        try {
          handler.resolve(await _dio.fetch<Object?>(options));
        } on DioException catch (retryError) {
          handler.next(retryError);
        }
      case RefreshOutcome.rejected:
        handler.next(err.copyWith(error: const SessionExpiredFailure()));
      case RefreshOutcome.unavailable:
        handler.next(err.copyWith(error: const NetworkFailure()));
    }
  }
}
