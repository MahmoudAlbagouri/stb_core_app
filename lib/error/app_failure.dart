/// كل خطأ يصل طبقة العرض من هذا النوع، ورسالته جاهزة للعرض.
sealed class AppFailure implements Exception {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// لم نصل للسيرفر أصلاً.
final class NetworkFailure extends AppFailure {
  const NetworkFailure()
    : super('انقطع الاتصال بالسيرفر — تحقّق من الإنترنت ثم أعد المحاولة');
}

/// السيرفر خلف البروكسي متوقف مؤقتاً (502/503/504).
final class ServerBusyFailure extends AppFailure {
  const ServerBusyFailure()
    : super('السيرفر غير متاح الآن — أعد المحاولة بعد قليل');
}

/// رفض السيرفر الجلسة صراحة: المستخدم يُعاد لتسجيل الدخول.
final class SessionExpiredFailure extends AppFailure {
  const SessionExpiredFailure() : super('انتهت الجلسة — سجّل الدخول من جديد');
}

/// اشتراك الشركة متوقف أو الميزة خارج باقتها. لا يعرض التطبيق أي دعوة للشراء.
final class SubscriptionFailure extends AppFailure {
  const SubscriptionFailure()
    : super('اشتراك شركتك غير سارٍ أو الميزة غير متاحة — راجع إدارة شركتك');
}

/// رد خطأ من السيرفر برسالته العربية (تحقق، صلاحية، قاعدة عمل).
final class ApiFailure extends AppFailure {
  const ApiFailure(super.message, {required this.statusCode});

  final int statusCode;
}

/// أي شيء غير متوقع (رد لا نفهم شكله مثلاً).
final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure([super.message = 'حدث خطأ غير متوقع، حاول مرة أخرى']);
}

/// يحوّل أي استثناء إلى `AppFailure`، فلا يرى المستخدم نص خطأ تقني.
AppFailure toFailure(Object error) =>
    error is AppFailure ? error : const UnexpectedFailure();
