import 'package:flutter_bloc/flutter_bloc.dart';

import '../error/app_failure.dart';
import 'resource_state.dart';

/// أساس كل شاشة تقرأ بيانات: تحميل، خطأ، إعادة محاولة، وسحب للتحديث بلا إخفاء
/// ما هو معروض. الـ Cubit الفعلي يحدد الجلب فقط:
///
/// ```dart
/// class PayslipsCubit extends ResourceCubit<List<Payslip>> {
///   PayslipsCubit(PayslipsRepository repository) : super(repository.list);
/// }
/// ```
class ResourceCubit<T> extends Cubit<ResourceState<T>> {
  ResourceCubit(this._fetch) : super(ResourceLoading<T>());

  final Future<T> Function() _fetch;

  /// تحميل كامل، يعرض حالة التحميل.
  Future<void> load() async {
    emit(ResourceLoading<T>());
    await _run();
  }

  /// تحديث بصمت: ما هو معروض يبقى حتى يصل الجديد.
  Future<void> refresh() => _run();

  /// يضع نتيجة وصلت من عملية أخرى (البصمة تعيد حالة اليوم مثلاً).
  void replace(T data) {
    if (!isClosed) emit(ResourceLoaded<T>(data));
  }

  int _latest = 0;

  /// رد جلب قديم وصل بعد أحدث منه (بحث أثناء الكتابة) يُهمل.
  Future<void> _run() async {
    final previous = state.dataOrNull;
    final call = ++_latest;
    try {
      final data = await _fetch();
      if (!isClosed && call == _latest) emit(ResourceLoaded<T>(data));
    } on Object catch (error) {
      if (isClosed || call != _latest) return;
      final failure = toFailure(error);
      emit(
        previous == null
            ? ResourceFailed<T>(failure)
            : ResourceLoaded<T>(previous, refreshError: failure),
      );
    }
  }
}
