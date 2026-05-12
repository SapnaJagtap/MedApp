// lib/core/api/api_client.dart

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';
import '../constants/app_constants.dart';

final _logger = Logger(
  printer: PrettyPrinter(methodCount: 0, errorMethodCount: 5, lineLength: 80),
);

class ApiClient {
  static Dio? _instance;
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static Dio get instance {
    _instance ??= _createDio();
    return _instance!;
  }

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      _AuthInterceptor(_storage),
      _LoggingInterceptor(),
      _ErrorInterceptor(),
    ]);

    return dio;
  }

  static void reset() {
    _instance = null;
  }
}

class _AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;

  _AuthInterceptor(this._storage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth for public endpoints
    final publicPaths = [
      ApiEndpoints.login,
      ApiEndpoints.register,
      ApiEndpoints.googleAuth,
      ApiEndpoints.appleAuth,
      ApiEndpoints.checkEmail,
      ApiEndpoints.checkUsername,
      ApiEndpoints.forgotPassword,
      ApiEndpoints.resetPassword,
      ApiEndpoints.verify,
      ApiEndpoints.test,
    ];

    final isPublic = publicPaths.any((p) => options.path.startsWith(p));
    if (!isPublic) {
      final token = await _storage.read(key: AppConstants.tokenKey);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }
}

class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.d(
      '→ ${options.method} ${options.path}\n'
      'Headers: ${options.headers}\n'
      'Data: ${options.data}',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.d(
      '← ${response.statusCode} ${response.requestOptions.path}\n'
      'Data: ${response.data}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e(
      '✗ ${err.response?.statusCode} ${err.requestOptions.path}\n'
      'Error: ${err.message}\n'
      'Response: ${err.response?.data}',
    );
    handler.next(err);
  }
}

class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final apiError = ApiError.fromDioError(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: apiError,
        response: err.response,
        type: err.type,
      ),
    );
  }
}

class ApiError {
  final String message;
  final int? statusCode;
  final List<String> details;
  final String? timestamp;

  const ApiError({
    required this.message,
    this.statusCode,
    this.details = const [],
    this.timestamp,
  });

  factory ApiError.fromDioError(DioException err) {
    final response = err.response;
    if (response != null && response.data is Map) {
      final data = response.data as Map;
      final details = <String>[];
      if (data['details'] is List) {
        details.addAll((data['details'] as List).map((e) => e.toString()));
      }
      return ApiError(
        message: data['message']?.toString() ?? _defaultMessage(err),
        statusCode: response.statusCode,
        details: details,
        timestamp: data['timestamp']?.toString(),
      );
    }

    return ApiError(
      message: _defaultMessage(err),
      statusCode: response?.statusCode,
    );
  }

  static String _defaultMessage(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timed out. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Server took too long to respond.';
      case DioExceptionType.sendTimeout:
        return 'Request timed out. Check your connection.';
      case DioExceptionType.connectionError:
        return 'Unable to connect. Check your internet connection.';
      default:
        final code = err.response?.statusCode;
        if (code == 401) return 'Session expired. Please log in again.';
        if (code == 403) return 'You do not have permission to do this.';
        if (code == 404) return 'The requested resource was not found.';
        if (code == 500) return 'Server error. Please try again later.';
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  String toString() => message;
}

// Result type for safe API calls
typedef ApiResult<T> = Future<({T? data, ApiError? error})>;

Future<({T? data, ApiError? error})> safeApiCall<T>(
  Future<T> Function() call,
) async {
  try {
    final data = await call();
    return (data: data, error: null);
  } on DioException catch (e) {
    final error = e.error is ApiError ? e.error as ApiError : ApiError.fromDioError(e);
    return (data: null, error: error);
  } catch (e) {
    return (data: null, error: ApiError(message: e.toString()));
  }
}
