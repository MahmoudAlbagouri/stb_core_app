import 'dart:convert';

import 'package:equatable/equatable.dart';

import '../utils/json.dart';

/// هوية المستخدم وصلاحياته — المصدر الوحيد للصلاحيات في التطبيق، مثل
/// `stores/access.ts` في الويب. السيرفر هو الحاكم في كل طلب؛ التطبيق يخفي
/// ويوضّح فقط.
///
/// المصدر: لقطة الوصول (`GET /auth/me`) كما يحسبها السيرفر الآن. التوكن
/// الخفيف (`ver: 2`) يحمل الهوية فقط، فقبل وصول اللقطة تكون الصلاحيات فارغة
/// (`accessVersion == null`)، والتوكن القديم يحملها كما كان.
class Session extends Equatable {
  const Session({
    required this.userId,
    required this.isSuperAdmin,
    required this.isSystemAdmin,
    required this.isDisclaimerAccepted,
    required this.permissions,
    this.tenantId,
    this.employeeId,
    this.roleName,
    this.country,
    this.currency,
    this.timezone,
    this.accessVersion,
    this.teamScoped = false,
  });

  /// يفك توكن الوصول ولو كان منتهياً (الهوية تبقى متاحة حتى يُجدَّد).
  /// `null` لتوكن تالف.
  static Session? fromAccessToken(String token) {
    final claims = decodeJwtClaims(token);
    final userId = claims?.strOrNull('sub');
    if (claims == null || userId == null) return null;

    final role = claims.mapOrNull('role');
    return Session(
      userId: userId,
      tenantId: claims.strOrNull('tenantId'),
      employeeId: claims.strOrNull('employeeId'),
      isSuperAdmin: claims.flag('isSuperAdmin'),
      isSystemAdmin: claims.flag('isSystemAdmin'),
      isDisclaimerAccepted: claims.flag('isDisclaimerAccepted'),
      roleName: role?.strOrNull('name'),
      permissions:
          role
              ?.mapList('permissions')
              .map((permission) => permission.str('name'))
              .toSet() ??
          const {},
      country: claims.strOrNull('country'),
      currency: claims.strOrNull('currency'),
      timezone: claims.strOrNull('timezone'),
    );
  }

  /// من لقطة الوصول (`GET /auth/me`). `null` للقطة ناقصة.
  static Session? fromAccessSnapshot(JsonMap snapshot) {
    final user = snapshot.mapOrNull('user');
    final userId = user?.strOrNull('id');
    if (user == null || userId == null) return null;

    final locale = snapshot.mapOrNull('locale');
    return Session(
      userId: userId,
      tenantId: user.strOrNull('tenantId'),
      employeeId: user.strOrNull('employeeId'),
      isSuperAdmin: user.flag('isSuperAdmin'),
      isSystemAdmin: user.flag('isSystemAdmin'),
      isDisclaimerAccepted: user.flag('isDisclaimerAccepted'),
      roleName: user.mapOrNull('role')?.strOrNull('name'),
      permissions: snapshot.strList('permissions').toSet(),
      country: locale?.strOrNull('country'),
      currency: locale?.strOrNull('currency'),
      timezone: locale?.strOrNull('timezone'),
      accessVersion: snapshot.strOrNull('version'),
      teamScoped: snapshot.strOrNull('dataScope') == 'team',
    );
  }

  final String userId;
  final String? tenantId;
  final String? employeeId;
  final bool isSuperAdmin;
  final bool isSystemAdmin;
  final bool isDisclaimerAccepted;
  final String? roleName;
  final Set<String> permissions;
  final String? country;
  final String? currency;
  final String? timezone;

  /// بصمة الصلاحيات من لقطة الوصول؛ `null` = الصلاحيات من التوكن لا من السيرفر.
  /// كل رد يحمل `X-Access-Version`: اختلافها يعني إعادة طلب اللقطة.
  final String? accessVersion;

  /// نطاق دوره «فريقه فقط»: يرى نفسه ومن تحت إدارته، وإجراءات الشركة كلها
  /// (المسير، المستخدمون، الإرسال الجماعي) يرفضها السيرفر. سيرفر أقدم = false.
  final bool teamScoped;

  @override
  List<Object?> get props => [
    userId,
    tenantId,
    employeeId,
    isSuperAdmin,
    isSystemAdmin,
    isDisclaimerAccepted,
    roleName,
    permissions,
    country,
    currency,
    timezone,
    accessVersion,
    teamScoped,
  ];
}

/// يقرأ حمولة JWT بلا تحقق من التوقيع: التوقيع مسؤولية السيرفر.
JsonMap? decodeJwtClaims(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return null;
  try {
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final decoded = jsonDecode(payload);
    return decoded is Map ? decoded.cast<String, dynamic>() : null;
  } on FormatException {
    return null;
  }
}
