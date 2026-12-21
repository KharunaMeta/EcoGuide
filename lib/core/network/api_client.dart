import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';
import '../utils/app_exceptions.dart';

/// Thin Dio wrapper used by every real (non-mock) repository.
///
/// * Adds `Authorization: Bearer <jwt>` from [TokenStorage].
/// * Maps transport/HTTP failures to typed [AppException]s.
/// * Calls [onSessionExpired] on HTTP 401 so AuthCubit can log the user out.
/// * Unwraps an optional `{ "data": ... }` envelope (see BACKEND_INTEGRATION.md).
class ApiClient {
  ApiClient({required TokenStorage tokens, Dio? dio})
      : dio = dio ??
            Dio(BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
              headers: {'Accept': 'application/json'},
            )) {
    this.dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokens.read();
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) onSessionExpired?.call();
        handler.next(error);
      },
    ));
  }

  final Dio dio;

  /// Assigned by AuthCubit after construction.
  void Function()? onSessionExpired;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => dio.get<dynamic>(path, queryParameters: query));

  Future<dynamic> post(String path, {Object? data}) =>
      _send(() => dio.post<dynamic>(path, data: data));

  Future<dynamic> patch(String path, {Object? data}) =>
      _send(() => dio.patch<dynamic>(path, data: data));

  /// Multipart upload (images). [fields] are plain form fields, [filePath] the image.
  Future<dynamic> postMultipart(
    String path, {
    required Map<String, dynamic> fields,
    String? filePath,
    String fileField = 'image',
  }) async {
    final form = FormData.fromMap({
      ...fields,
      if (filePath != null) fileField: await MultipartFile.fromFile(filePath),
    });
    return _send(() => dio.post<dynamic>(path, data: form), isUpload: true);
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() call, {bool isUpload = false}) async {
    try {
      final response = await call();
      return unwrap(response.data);
    } on DioException catch (e) {
      throw _map(e, isUpload: isUpload);
    }
  }

  static dynamic unwrap(dynamic body) =>
      body is Map<String, dynamic> && body.containsKey('data') ? body['data'] : body;

  AppException _map(DioException e, {required bool isUpload}) {
    final status = e.response?.statusCode;
    final serverMessage = _messageFrom(e.response?.data);
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return isUpload ? const UploadException() : const OfflineException();
      default:
        break;
    }
    if (status == 401) {
      return serverMessage != null
          ? InvalidCredentialsException(serverMessage)
          : const SessionExpiredException();
    }
    if (status == 409) return EmailAlreadyUsedException(serverMessage ?? 'This item already exists.');
    if (status != null && status >= 500) return const ServerException();
    if (isUpload) return UploadException(serverMessage ?? 'We could not upload your image. Please try again.');
    return AppException(serverMessage ?? 'Request failed. Please try again.');
  }

  static String? _messageFrom(dynamic body) {
    if (body is Map && body['message'] is String) return body['message'] as String;
    return null;
  }
}
