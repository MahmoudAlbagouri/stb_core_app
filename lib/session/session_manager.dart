import 'dart:async';
import 'dart:convert';

import '../utils/json.dart';
import 'access_snapshot_storage.dart';
import 'auth_tokens.dart';
import 'session.dart';
import 'token_storage.dart';

/// يملك التوكنين ولقطة الوصول والجلسة الحالية، ويبث كل تغيير فيها. `AuthBloc`
/// يستمع له، فتجديد يكشف صلاحية جديدة أو جلسة منتهية يصل الواجهة بلا أي
/// استدعاء منها.
///
/// الصلاحيات من لقطة الوصول (`GET /auth/me`، يجلبها `AccessSync`) لا من
/// التوكن: التوكن الخفيف هوية فقط. `accessStale` يطلب لقطة جديدة: لا لقطة
/// لهذا المستخدم بعد، أو ردّ السيرفر ببصمة صلاحيات غير التي عندنا.
class SessionManager {
  SessionManager(this._storage, {AccessSnapshotStorage? snapshots})
    : _snapshots = snapshots;

  final TokenStorage _storage;
  final AccessSnapshotStorage? _snapshots;
  final _changes = StreamController<Session?>.broadcast();
  final _stale = StreamController<void>.broadcast();

  AuthTokens? _tokens;
  JsonMap? _snapshot;
  Session? _current;

  Stream<Session?> get changes => _changes.stream;

  /// لقطة الوصول قديمة أو غائبة: `AccessSync` يعيد طلبها.
  Stream<void> get accessStale => _stale.stream;

  Session? get current => _current;
  String? get accessToken => _tokens?.accessToken;
  String? get refreshToken => _tokens?.refreshToken;

  /// يعيد الجلسة المحفوظة عند فتح التطبيق (بلقطة وصولها إن وُجدت).
  Future<Session?> restore() async {
    final tokens = await _storage.read();
    final fromToken = tokens == null
        ? null
        : Session.fromAccessToken(tokens.accessToken);
    if (tokens != null && fromToken == null) await _storage.clear();
    _tokens = fromToken == null ? null : tokens;
    _snapshot = fromToken == null ? null : await _readSnapshot(fromToken);
    _publish(_sessionFor(fromToken));
    return _current;
  }

  /// توكنات جديدة (دخول، تجديد، إقرار). اللقطة تبقى ما دام المستخدم نفسه:
  /// التوكن الخفيف لا يحمل صلاحيات فلا يمسح ما عرفناه.
  Future<void> establish(AuthTokens tokens) async {
    _tokens = tokens;
    await _storage.write(tokens);
    final fromToken = Session.fromAccessToken(tokens.accessToken);
    if (!_snapshotBelongsTo(fromToken)) {
      _snapshot = null;
      await _snapshots?.clear();
    }
    _publish(_sessionFor(fromToken));
  }

  /// لقطة وصول من السيرفر: مصدر الصلاحيات من الآن.
  Future<void> applySnapshot(JsonMap snapshot) async {
    final session = Session.fromAccessSnapshot(snapshot);
    if (session == null) return;
    // لقطة لمستخدم غير صاحب الجلسة (خرج ودخل غيره أثناء الطلب): لا تُطبَّق
    final tokens = _tokens;
    final owner = tokens == null
        ? null
        : Session.fromAccessToken(tokens.accessToken);
    if (owner == null || owner.userId != session.userId) return;
    _snapshot = snapshot;
    await _snapshots?.write(jsonEncode(snapshot));
    _publish(session);
  }

  /// بصمة الصلاحيات من ترويسة رد (`X-Access-Version`).
  void noteAccessVersion(String? version) {
    final current = _current;
    if (version == null || current == null) return;
    if (version != current.accessVersion) _stale.add(null);
  }

  Future<void> clear() async {
    _tokens = null;
    _snapshot = null;
    await _storage.clear();
    await _snapshots?.clear();
    _publish(null);
  }

  bool _snapshotBelongsTo(Session? fromToken) {
    final snapshot = _snapshot;
    return snapshot != null &&
        fromToken != null &&
        Session.fromAccessSnapshot(snapshot)?.userId == fromToken.userId;
  }

  /// من اللقطة إن كانت لصاحب التوكن، وإلا من التوكن (ونطلب لقطة).
  Session? _sessionFor(Session? fromToken) {
    if (fromToken == null) return null;
    final snapshot = _snapshot;
    if (snapshot != null && _snapshotBelongsTo(fromToken)) {
      return Session.fromAccessSnapshot(snapshot);
    }
    _stale.add(null);
    return fromToken;
  }

  Future<JsonMap?> _readSnapshot(Session owner) async {
    final raw = await _snapshots?.read();
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final snapshot = decoded.cast<String, dynamic>();
      return Session.fromAccessSnapshot(snapshot)?.userId == owner.userId
          ? snapshot
          : null;
    } on FormatException {
      return null;
    }
  }

  void _publish(Session? session) {
    _current = session;
    _changes.add(session);
  }

  Future<void> dispose() async {
    await _changes.close();
    await _stale.close();
  }
}
