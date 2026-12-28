import 'package:dio/dio.dart';

import '../error/app_failure.dart';
import '../utils/json.dart';
import 'api_error_parser.dart';

/// علامة على الطلب: `false` = بلا توكن (الدخول واستعادة كلمة المرور).
const authExtraKey = 'stb_auth';

/// المدخل الوحيد للسيرفر. يفك غلاف الرد الموحّد
/// `{ success, message, statusCode, data }` ويرمي `AppFailure` فقط، فلا تعرف
/// بقية الطبقات شيئاً عن Dio.
class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

  Future<JsonMap> getMap(String path, {Map<String, dynamic>? query}) async =>
      _asMap(await _send('GET', path, query: query));

  Future<List<JsonMap>> getList(
    String path, {
    Map<String, dynamic>? query,
  }) async => _asList(await _send('GET', path, query: query));

  /// [headers]: ترويسات إضافية (الدخول يطلب التوكن الخفيف: `X-Auth-Version`).
  Future<JsonMap> postMap(
    String path, {
    Object? body,
    bool auth = true,
    Map<String, String>? headers,
  }) async => _asMap(
    await _send('POST', path, body: body, auth: auth, headers: headers),
  );

  /// [bearer]: توكن صريح بدل توكن الوصول (الخروج يُرسل بتوكن التجديد).
  Future<void> post(
    String path, {
    Object? body,
    bool auth = true,
    String? bearer,
  }) => _send('POST', path, body: body, auth: auth, bearer: bearer);

  Future<void> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<void> delete(String path) => _send('DELETE', path);

  /// طلب حفظ بأي طريقة وترويسات إضافية (مفتاح العملية لطابور العمل بلا
  /// إنترنت مثلاً). يعيد ما في `data` كما هو.
  Future<Object?> request(
    String method,
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) => _send(method, path, body: body, headers: headers);

  /// رفع ملف (`multipart`) في الحقل `files`: يعيد ما يعيده السيرفر لكل ملف.
  Future<List<JsonMap>> upload(
    String path, {
    required List<int> bytes,
    required String filename,
  }) async => _asList(
    await _send(
      'POST',
      path,
      body: FormData.fromMap({
        'files': MultipartFile.fromBytes(bytes, filename: filename),
      }),
    ),
  );

  /// ملف يولّده السيرفر (قسيمة PDF) كما هو، بلا غلاف JSON.
  Future<List<int>> getBytes(String path) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        options: Options(
          responseType: ResponseType.bytes,
          // توليد PDF أبطأ من رد عادي
          receiveTimeout: const Duration(seconds: 60),
        ),
      );
      return response.data ?? const [];
    } on DioException catch (error) {
      throw failureFromDio(error);
    }
  }

  /// اتصال بث مفتوح (Server-Sent Events). قراءته وإغلاقه على المستدعي.
  Future<Stream<List<int>>> openStream(
    String path, {
    required CancelToken cancelToken,
  }) async {
    try {
      final response = await _dio.get<ResponseBody>(
        path,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          headers: {'Accept': 'text/event-stream'},
          // البث مفتوح بلا نهاية: لا مهلة استقبال
          receiveTimeout: Duration.zero,
        ),
      );
      return response.data!.stream;
    } on DioException catch (error) {
      throw failureFromDio(error);
    }
  }

  Future<Object?> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool auth = true,
    String? bearer,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          extra: {authExtraKey: auth},
          headers: {
            ...?headers,
            if (bearer != null) 'Authorization': 'Bearer $bearer',
          },
        ),
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      throw failureFromDio(error);
    }
  }

  Object? _unwrap(Object? body) =>
      body is Map && body.containsKey('success') ? body['data'] : body;

  JsonMap _asMap(Object? data) {
    if (data is Map) return data.cast<String, dynamic>();
    throw const UnexpectedFailure();
  }

  List<JsonMap> _asList(Object? data) {
    if (data is List) {
      return data.whereType<Map<dynamic, dynamic>>().map((item) {
        return item.cast<String, dynamic>();
      }).toList();
    }
    throw const UnexpectedFailure();
  }
}
