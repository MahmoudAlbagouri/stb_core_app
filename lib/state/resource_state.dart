import 'package:equatable/equatable.dart';

import '../error/app_failure.dart';

/// حالة أي بيانات تُجلب من السيرفر.
sealed class ResourceState<T> extends Equatable {
  const ResourceState();

  /// آخر بيانات معروفة، حتى أثناء التحديث أو بعد فشله.
  T? get dataOrNull => null;

  @override
  List<Object?> get props => const [];
}

final class ResourceLoading<T> extends ResourceState<T> {
  const ResourceLoading();
}

final class ResourceLoaded<T> extends ResourceState<T> {
  const ResourceLoaded(this.data, {this.refreshError});

  final T data;

  /// فشل تحديث ما كان معروضاً: تبقى البيانات، ويُبلَّغ المستخدم بتنبيه.
  final AppFailure? refreshError;

  @override
  T get dataOrNull => data;

  @override
  List<Object?> get props => [data, refreshError];
}

final class ResourceFailed<T> extends ResourceState<T> {
  const ResourceFailed(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}
