/// قواعد التحقق في النماذج — نفس قواعد DTO في الباك إند ونفس رسائله. التحقق
/// هنا لراحة المستخدم فقط؛ السيرفر هو الحاكم.
abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'البريد الإلكتروني مطلوب';
    return _email.hasMatch(text) ? null : 'البريد الإلكتروني غير صالح';
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'كلمة المرور مطلوبة';
    return text.length < 6 ? 'كلمة المرور يجب أن لا تقل عن 6 أحرف' : null;
  }

  static String? newPassword(String? value) => (value?.length ?? 0) < 8
      ? 'كلمة المرور الجديدة يجب أن تكون 8 أحرف على الأقل'
      : null;

  static String? resetCode(String? value) => value?.trim().length != 12
      ? 'يجب أن يكون رمز التحقق مكوناً من 12 رقماً'
      : null;

  static String? Function(String?) minAmount(num minimum, String message) =>
      (value) {
        final amount = num.tryParse(value?.trim() ?? '');
        return amount == null || amount < minimum ? message : null;
      };

  static String? Function(String?) minLength(int length, String message) =>
      (value) => (value?.trim().length ?? 0) < length ? message : null;
}
