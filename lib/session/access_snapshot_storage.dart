import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// لقطة الوصول الأخيرة (`GET /auth/me`) على الجهاز: التطبيق يفتح بصلاحياته
/// الصحيحة فوراً وبلا إنترنت، ثم يجدّدها في الخلفية.
abstract interface class AccessSnapshotStorage {
  Future<String?> read();
  Future<void> write(String json);
  Future<void> clear();
}

class SecureAccessSnapshotStorage implements AccessSnapshotStorage {
  const SecureAccessSnapshotStorage(this._storage);

  static const _key = 'stb_access_snapshot';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String json) => _storage.write(key: _key, value: json);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
