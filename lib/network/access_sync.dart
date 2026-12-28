import 'dart:async';

import '../error/app_failure.dart';
import '../session/session_manager.dart';
import 'api_client.dart';

/// ترويسات الدخول: توكن هوية خفيف، والصلاحيات من `GET /auth/me`. بدونها
/// يصدر السيرفر التوكن القديم بالصلاحيات (لنسخ التطبيق التي لم تتحدث).
const thinTokenHeaders = {'X-Auth-Version': '2'};

/// يجلب لقطة الوصول (`GET /auth/me`) — هوية المستخدم وصلاحياته كما يحسبها
/// السيرفر الآن — ويسلّمها لـ `SessionManager`. يعمل وحده حين تطلبها الجلسة
/// (`accessStale`: دخول، أو لقطة غائبة، أو بصمة صلاحيات تغيّرت في رد)، وتنتظره
/// شاشة الدخول قبل أن تقرر.
///
/// طلب واحد في اللحظة الواحدة. بلا إنترنت تبقى اللقطة المحفوظة.
class AccessSync {
  AccessSync(this._session, this._api);

  final SessionManager _session;
  final ApiClient _api;

  Future<bool>? _inFlight;
  StreamSubscription<void>? _subscription;

  /// يبدأ الاستماع لطلبات الجلسة. مرة واحدة عند بناء التطبيق.
  void start() {
    _subscription ??= _session.accessStale.listen((_) => unawaited(load()));
  }

  /// `true` إن وصلت لقطة وطُبّقت.
  Future<bool> load() => _inFlight ??= _run().whenComplete(() {
    _inFlight = null;
  });

  Future<bool> _run() async {
    if (_session.accessToken == null) return false;
    try {
      await _session.applySnapshot(await _api.getMap('/auth/me'));
      return true;
    } on AppFailure {
      // بلا إنترنت، أو سيرفر أقدم بلا /auth/me: تبقى الصلاحيات كما هي
      return false;
    }
  }

  Future<void> dispose() async => _subscription?.cancel();
}
