import 'dart:developer' as developer;
import 'package:dio/dio.dart';

/// ANSI color codes for terminal output
class _Colors {
  static const String green = '\x1B[32m';
  static const String reset = '\x1B[0m';
  static const String red = '\x1B[31m';
}

/// API logging interceptor for Dio
class ApiLoggerInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Print in green color
    print('${_Colors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_Colors.reset}');
    print('${_Colors.green}🚀 API REQUEST${_Colors.reset}');
    print('${_Colors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_Colors.reset}');
    print('${_Colors.green}📡 Method: ${options.method}${_Colors.reset}');
    print('${_Colors.green}🌐 URL: ${options.uri}${_Colors.reset}');
    print('${_Colors.green}📤 Headers: ${options.headers}${_Colors.reset}');
    print('${_Colors.green}📤 Query Parameters: ${options.queryParameters}${_Colors.reset}');
    if (options.data != null) {
      print('${_Colors.green}📤 Body: ${options.data}${_Colors.reset}');
    }
    print('${_Colors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_Colors.reset}\n');

    // Also log to developer console
    developer.log(
      '🚀 API Request: ${options.method} ${options.uri}',
      name: 'API',
    );
    developer.log(
      '📤 Headers: ${options.headers}',
      name: 'API',
    );
    developer.log(
      '📤 Query Parameters: ${options.queryParameters}',
      name: 'API',
    );
    if (options.data != null) {
      developer.log(
        '📤 Body: ${options.data}',
        name: 'API',
      );
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Print in green color
    print('${_Colors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_Colors.reset}');
    print('${_Colors.green}✅ API RESPONSE${_Colors.reset}');
    print('${_Colors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_Colors.reset}');
    print('${_Colors.green}📊 Status Code: ${response.statusCode}${_Colors.reset}');
    print('${_Colors.green}🌐 URL: ${response.requestOptions.uri}${_Colors.reset}');
    print('${_Colors.green}📥 Response Headers: ${response.headers}${_Colors.reset}');
    print('${_Colors.green}📥 Response Data: ${response.data}${_Colors.reset}');
    print('${_Colors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_Colors.reset}\n');

    // Also log to developer console
    developer.log(
      '✅ API Response: ${response.statusCode} ${response.requestOptions.uri}',
      name: 'API',
    );
    developer.log(
      '📥 Response Data: ${response.data}',
      name: 'API',
    );
    developer.log(
      '📥 Response Headers: ${response.headers}',
      name: 'API',
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Print in red color for errors
    print('${_Colors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_Colors.reset}');
    print('${_Colors.red}❌ API ERROR${_Colors.reset}');
    print('${_Colors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_Colors.reset}');
    print('${_Colors.red}🔴 Error Type: ${err.type}${_Colors.reset}');
    print('${_Colors.red}🌐 URL: ${err.requestOptions.uri}${_Colors.reset}');
    print('${_Colors.red}📡 Method: ${err.requestOptions.method}${_Colors.reset}');
    print('${_Colors.red}📊 Status Code: ${err.response?.statusCode ?? 'N/A'}${_Colors.reset}');
    print('${_Colors.red}📤 Request Headers: ${err.requestOptions.headers}${_Colors.reset}');
    print('${_Colors.red}📤 Query Parameters: ${err.requestOptions.queryParameters}${_Colors.reset}');
    print('${_Colors.red}📥 Error Response Data: ${err.response?.data ?? err.message}${_Colors.reset}');
    print('${_Colors.red}💬 Error Message: ${err.message}${_Colors.reset}');
    print('${_Colors.red}📚 Stack Trace: ${err.stackTrace}${_Colors.reset}');
    print('${_Colors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_Colors.reset}\n');

    // Also log to developer console
    developer.log(
      '❌ API Error: ${err.type}',
      name: 'API',
      error: err,
      stackTrace: err.stackTrace,
    );
    developer.log(
      '❌ Error URL: ${err.requestOptions.uri}',
      name: 'API',
    );
    developer.log(
      '❌ Error Method: ${err.requestOptions.method}',
      name: 'API',
    );
    developer.log(
      '❌ Error Status Code: ${err.response?.statusCode}',
      name: 'API',
    );
    developer.log(
      '❌ Error Response Data: ${err.response?.data}',
      name: 'API',
    );
    developer.log(
      '❌ Error Message: ${err.message}',
      name: 'API',
    );
    super.onError(err, handler);
  }
}
