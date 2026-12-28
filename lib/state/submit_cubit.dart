import 'package:flutter_bloc/flutter_bloc.dart';

import '../error/app_failure.dart';

enum SubmitStatus { idle, submitting, succeeded, failed }

class SubmitState {
  const SubmitState(this.status, {this.failure});

  final SubmitStatus status;
  final AppFailure? failure;

  bool get isSubmitting => status == SubmitStatus.submitting;
}

/// حالة زر الإرسال في أي نموذج: يمنع الإرسال المزدوج ويوحّد عرض الخطأ.
class SubmitCubit extends Cubit<SubmitState> {
  SubmitCubit() : super(const SubmitState(SubmitStatus.idle));

  Future<void> run(Future<void> Function() action) async {
    if (state.isSubmitting) return;
    emit(const SubmitState(SubmitStatus.submitting));
    try {
      await action();
      if (!isClosed) emit(const SubmitState(SubmitStatus.succeeded));
    } on Object catch (error) {
      if (!isClosed) {
        emit(SubmitState(SubmitStatus.failed, failure: toFailure(error)));
      }
    }
  }
}
