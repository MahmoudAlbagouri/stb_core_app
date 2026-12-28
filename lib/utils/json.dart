import 'package:decimal/decimal.dart';

typedef JsonMap = Map<String, dynamic>;

/// قراءة آمنة لاستجابات السيرفر. أعمدة `decimal` تصل نصوصاً (`"1500.000"`)
/// أو أرقاماً حسب المسار، فلا يقرأها أي مُحوِّل مباشرة.
extension JsonRead on JsonMap {
  String? strOrNull(String key) {
    final value = this[key];
    if (value == null) return null;
    final text = value.toString();
    return text.isEmpty ? null : text;
  }

  String str(String key, [String fallback = '']) => strOrNull(key) ?? fallback;

  int? intOrNull(String key) => _asNum(this[key])?.toInt();

  int integer(String key, [int fallback = 0]) => intOrNull(key) ?? fallback;

  double? doubleOrNull(String key) => _asNum(this[key])?.toDouble();

  bool flag(String key) => this[key] == true;

  /// مبلغ مالي: لا يمر بـ `double` أبداً.
  Decimal money(String key) => moneyOrNull(key) ?? Decimal.zero;

  Decimal? moneyOrNull(String key) {
    final value = this[key];
    if (value == null) return null;
    return Decimal.tryParse(value.toString());
  }

  /// لحظة زمنية بتوقيت UTC.
  DateTime? instant(String key) {
    final value = strOrNull(key);
    return value == null ? null : DateTime.tryParse(value)?.toUtc();
  }

  /// تاريخ بلا وقت (`YYYY-MM-DD` أو ISO كامل): يُؤخذ اليوم كما هو بلا تحويل
  /// منطقة زمنية، حتى لا يتحرك يوماً.
  DateTime? day(String key) {
    final value = strOrNull(key);
    if (value == null || value.length < 10) return null;
    final parsed = DateTime.tryParse(value.substring(0, 10));
    return parsed == null
        ? null
        : DateTime.utc(parsed.year, parsed.month, parsed.day);
  }

  JsonMap? mapOrNull(String key) {
    final value = this[key];
    return value is Map ? value.cast<String, dynamic>() : null;
  }

  /// كائن فرعي، أو كائن فارغ إن غاب: القراءة بعده تعيد القيم الافتراضية.
  JsonMap obj(String key) => mapOrNull(key) ?? const {};

  List<JsonMap> mapList(String key) {
    final value = this[key];
    if (value is! List) return const [];
    return value.whereType<Map<dynamic, dynamic>>().map((item) {
      return item.cast<String, dynamic>();
    }).toList();
  }

  List<String> strList(String key) {
    final value = this[key];
    if (value is! List) return const [];
    return value.map((item) => item.toString()).toList();
  }
}

num? _asNum(Object? value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value);
  return null;
}
