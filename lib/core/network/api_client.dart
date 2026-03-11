import 'package:dio/dio.dart';
import '../auth/auth_interceptor.dart';

class ApiClient {
  late final Dio dio;

  ApiClient({AuthInterceptor? authInterceptor}) {
    dio = Dio(
      BaseOptions(
        // baseUrl: 'https://api.dluan.io.vn/ai-expense-tracker/',
        baseUrl: 'http://app.local/ai-expense-tracker/',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    if (authInterceptor != null) {
      dio.interceptors.add(authInterceptor);
    }

    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
      ),
    );
  }
}
