import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DioClient {
  static final Dio instance = _create();

  static Dio _create() {
    final dio = Dio(BaseOptions(
      baseUrl: 'http://10.0.2.2:3000/api', // Simulator IP routing natively across standard OS localhost configs
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));

    const storage = FlutterSecureStorage();

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.read(key: 'accessToken');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final refreshToken = await storage.read(key: 'refreshToken');
          if (refreshToken != null) {
            try {
               final refreshAttempt = await Dio().post(
                  'http://10.0.2.2:3000/api/auth/refresh',
                  data: { 'token': refreshToken }
               );
               
               if (refreshAttempt.data['success']) {
                  final newTokens = refreshAttempt.data['data'];
                  await storage.write(key: 'accessToken', value: newTokens['accessToken']);
                  
                  // Re-attempt initial failed request seamlessly!
                  error.requestOptions.headers['Authorization'] = 'Bearer ${newTokens['accessToken']}';
                  final retry = await Dio().fetch(error.requestOptions);
                  return handler.resolve(retry);
               }
            } catch (retryError) {
               // Ignore and proceed to error state, trigger robust logout on outer bindings
            }
          }
        }
        return handler.next(error);
      }
    ));

    return dio;
  }
}
