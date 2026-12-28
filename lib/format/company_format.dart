import 'package:decimal/decimal.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import 'currencies.dart';

/// تنسيق المبالغ والأوقات بعملة الشركة ومنطقتها الزمنية — لا بتوقيت الجوال،
/// فيرى الجميع نفس الساعة أينما كانوا. الأرقام لاتينية مثل الويب.
class CompanyFormat {
  CompanyFormat({String? currency, String? timezone})
    : currency = currencyOf(currency),
      _location = _locationOf(timezone);

  final CurrencyInfo currency;
  final tz.Location? _location;

  static tz.Location? _locationOf(String? name) {
    if (name == null) return null;
    try {
      return tz.getLocation(name);
    } on tz.LocationNotFoundException {
      return null;
    }
  }

  /// `1,500.00` بخانات عملة الشركة، بلا رمزها.
  String number(Decimal value) => NumberFormat.decimalPatternDigits(
    locale: 'en_US',
    decimalDigits: currency.decimals,
  ).format(value.toDouble());

  /// كمية بلا أصفار زائدة: `135` و`2.5` (المبالغ وحدها بخانات العملة)
  String quantity(Decimal value) =>
      NumberFormat('#,##0.####', 'en_US').format(value.toDouble());

  /// `1,500.00 ر.س`
  String money(Decimal value) => '${number(value)} ${currency.symbol}';

  DateTime _zoned(DateTime instant) {
    final location = _location;
    return location == null
        ? instant.toLocal()
        : tz.TZDateTime.from(instant, location);
  }

  /// لحظة (UTC) لساعة بتوقيت الشركة في يوم: `9:00` يوم 5 بتوقيت الرياض
  /// هي نفسها أينما كان الجوال.
  DateTime instantAt(DateTime day, int hour, int minute) {
    final location = _location;
    return location == null
        ? DateTime(day.year, day.month, day.day, hour, minute).toUtc()
        : tz.TZDateTime(
            location,
            day.year,
            day.month,
            day.day,
            hour,
            minute,
          ).toUtc();
  }

  /// يوم الشركة الآن بلا وقت: جوال في منطقة أخرى لا يقدّم اليوم ولا يؤخره.
  DateTime today() {
    final now = _zoned(DateTime.now().toUtc());
    return DateTime.utc(now.year, now.month, now.day);
  }

  /// `3:45 م`
  String time(DateTime? instant) => instant == null
      ? '—'
      : DateFormat('h:mm a', 'ar').format(_zoned(instant));

  /// `31 أكتوبر 2026` — لتاريخ بلا وقت.
  String day(DateTime? date) =>
      date == null ? '—' : DateFormat('d MMMM y', 'ar').format(date);

  /// `31 أكتوبر` — حين تكفي السنة من السياق.
  String shortDay(DateTime? date) =>
      date == null ? '—' : DateFormat('d MMMM', 'ar').format(date);

  /// `السبت، 31 أكتوبر`
  String weekday(DateTime? date) =>
      date == null ? '—' : DateFormat('EEEE، d MMMM', 'ar').format(date);

  /// `31 أكتوبر، 3:45 م`
  String dateTime(DateTime? instant) => instant == null
      ? '—'
      : DateFormat('d MMMM، h:mm a', 'ar').format(_zoned(instant));

  /// `أكتوبر 2026`
  String month(int month, int year) =>
      DateFormat('MMMM y', 'ar').format(DateTime(year, month));
}

/// يوفّر تنسيق الشركة لكل الشاشات.
class CompanyFormatScope extends InheritedWidget {
  const CompanyFormatScope({
    required this.format,
    required super.child,
    super.key,
  });

  final CompanyFormat format;

  @override
  bool updateShouldNotify(CompanyFormatScope oldWidget) =>
      format != oldWidget.format;
}

extension CompanyFormatContext on BuildContext {
  CompanyFormat get fmt =>
      dependOnInheritedWidgetOfExactType<CompanyFormatScope>()!.format;
}
