import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../state/resource_cubit.dart';
import '../state/resource_state.dart';
import 'loading_skeleton.dart';
import 'state_views.dart';
import 'stb_feedback.dart';

/// يعرض أي `ResourceCubit`: هيكل تحميل، خطأ بإعادة محاولة، أو البيانات مع سحب
/// للتحديث. الشاشة تكتب حالة البيانات فقط، ويجب أن يكون [builder] قابلاً للتمرير.
class ResourceView<C extends ResourceCubit<T>, T> extends StatelessWidget {
  const ResourceView({
    required this.builder,
    this.isEmpty,
    this.empty,
    this.loading,
    super.key,
  });

  final Widget Function(BuildContext context, T data) builder;
  final bool Function(T data)? isEmpty;
  final Widget? empty;
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<C, ResourceState<T>>(
      listenWhen: (_, current) =>
          current is ResourceLoaded<T> && current.refreshError != null,
      listener: (context, state) {
        final error = (state as ResourceLoaded<T>).refreshError!;
        context.showError(error.message);
      },
      builder: (context, state) {
        final cubit = context.read<C>();
        return switch (state) {
          ResourceLoading<T>() => loading ?? const LoadingSkeleton(),
          ResourceFailed<T>(:final failure) => ErrorView(
            failure: failure,
            onRetry: cubit.load,
          ),
          ResourceLoaded<T>(:final data) => RefreshIndicator(
            onRefresh: cubit.refresh,
            child: empty != null && (isEmpty?.call(data) ?? false)
                ? empty!
                : builder(context, data),
          ),
        };
      },
    );
  }
}
