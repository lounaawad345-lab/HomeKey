import 'package:dio/dio.dart';

class DioFactory {
  static Dio? _dio;

  static const String baseUrl = 'http://192.168.1.10:8000/api/';

  static Dio getDio() {
    if (_dio == null) {
      _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'Accept': 'application/json',
          } ),
      );

      _dio!.interceptors.add(LogInterceptor(responseBody: true, requestBody: true));
    }
    return _dio!;
  }
}