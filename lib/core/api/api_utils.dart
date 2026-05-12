import 'package:dio/dio.dart';

class ApiResult<T> {
  final T? data;
  final String? error;

  ApiResult({this.data, this.error});
}

Future<ApiResult<T>> safeApiCall<T>(
  Future<T> Function() apiCall,
) async {
  try {
    final result = await apiCall();
    return ApiResult(data: result);
  } on DioException catch (e) {
    return ApiResult(
      error: e.message ?? 'Something went wrong',
    );
  } catch (e) {
    return ApiResult(
      error: e.toString(),
    );
  }
}
