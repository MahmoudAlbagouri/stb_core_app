import 'package:dio/dio.dart';

import '../error/app_failure.dart';

const _gatewayStatuses = {502, 503, 504};

/// يحوّل فشل Dio إلى `AppFailure` — نفس قواعد `useApi` في واجهة الويب.
AppFailure failureFromDio(DioException error) {
  final inner = error.error;
  if (inner is AppFailure) return inner;

  final response = error.response;
  if (response == null) return const NetworkFailure();

  final status = response.statusCode ?? 0;
  if (_gatewayStatuses.contains(status)) return const ServerBusyFailure();
  if (status == 402) return const SubscriptionFailure();

  return ApiFailure(
    extractMessage(response.data, 'تعذر تنفيذ الطلب ($status)'),
    statusCode: status,
  );
}

/// رسالة الخطأ من جسم الرد. أخطاء التحقق تصل قائمة، فنعرض أولها.
String extractMessage(Object? body, String fallback) {
  if (body is Map) {
    for (final candidate in [body['errors'], body['message']]) {
      if (candidate is List && candidate.isNotEmpty) {
        final first = candidate.first;
        if (first is String && first.isNotEmpty) return first;
      }
    }
    final message = body['message'];
    if (message is String && message.isNotEmpty) return message;
  }
  return fallback;
}
