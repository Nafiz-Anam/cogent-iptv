import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../errors/app_exception.dart';
import '../utils/logger.dart';

class DioClient {
  DioClient._() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: AppConstants.httpConnectTimeout,
        receiveTimeout: AppConstants.httpReceiveTimeout,
        headers: {
          'User-Agent': 'StreamLineTV/1.0 (Android)',
          'Accept': '*/*',
        },
      ),
    );
    _dio.interceptors.add(_LoggingInterceptor());
  }

  static final DioClient _instance = DioClient._();
  static DioClient get instance => _instance;

  late final Dio _dio;
  Dio get dio => _dio;

  Future<String> downloadText(String url) async {
    try {
      final response = await _dio.get<String>(
        url,
        options: Options(responseType: ResponseType.plain),
      );
      if (response.data == null || response.data!.isEmpty) {
        throw const NetworkException(
          message: 'Empty response from server',
          code: 'EMPTY_RESPONSE',
        );
      }
      return response.data!;
    } on DioException catch (e, st) {
      throw NetworkException(
        message: _dioErrorMessage(e),
        code: e.type.name,
        statusCode: e.response?.statusCode,
        stackTrace: st,
      );
    }
  }

  String _dioErrorMessage(DioException e) => switch (e.type) {
        DioExceptionType.connectionTimeout => 'Connection timed out',
        DioExceptionType.receiveTimeout => 'Server took too long to respond',
        DioExceptionType.badResponse =>
          'Server error: ${e.response?.statusCode}',
        DioExceptionType.connectionError => 'No internet connection',
        _ => e.message ?? 'Network error',
      };
}

class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.debug('HTTP → ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    AppLogger.debug(
      'HTTP ← ${response.statusCode} ${response.requestOptions.uri}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.error('HTTP ERR ${err.requestOptions.uri}', err);
    handler.next(err);
  }
}
