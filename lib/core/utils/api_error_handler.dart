import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:developer' as developer;

/// API error handler with connectivity check
class ApiErrorHandler {
  /// Check connectivity and handle API errors
  static Future<void> checkConnectivity() async {
    final connectivity = Connectivity();
    final result = await connectivity.checkConnectivity();
    final hasConnection = result == ConnectivityResult.mobile ||
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.ethernet;

    if (!hasConnection) {
      developer.log(
        '❌ No internet connection',
        name: 'ApiErrorHandler',
      );
      throw Exception('No internet connection. Please check your network.');
    }
  }

  /// Check if error indicates server is down
  static bool _isServerDown(DioException error) {
    // Check for timeout errors
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return true;
    }

    // Check for server error status codes (500-599)
    if (error.type == DioExceptionType.badResponse) {
      final statusCode = error.response?.statusCode;
      if (statusCode != null && statusCode >= 500 && statusCode < 600) {
        return true;
      }
    }

    // Check for connection errors
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.unknown) {
      if (error.message?.contains('SocketException') == true ||
          error.message?.contains('Failed host lookup') == true ||
          error.message?.contains('Connection refused') == true ||
          error.message?.contains('Network is unreachable') == true ||
          error.message?.contains('No route to host') == true) {
        return true;
      }
    }

    return false;
  }

  /// Handle DioException with proper error messages
  static String handleDioError(DioException error) {
    developer.log(
      '❌ DioException: ${error.type}',
      name: 'ApiErrorHandler',
      error: error,
    );

    // Check if server is down first
    if (_isServerDown(error)) {
      return 'Server is down. Please try again later.';
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Server is down. Please try again later.';

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final statusMessage = error.response?.data?['status_message'] as String?;
        
        switch (statusCode) {
          case 400:
            return statusMessage ?? 'Bad request. Please check your input.';
          case 401:
            return statusMessage ?? 'Unauthorized. Invalid API key.';
          case 403:
            return statusMessage ?? 'Forbidden. Access denied.';
          case 404:
            return statusMessage ?? 'Resource not found.';
          case 500:
          case 502:
          case 503:
          case 504:
            return 'Server is down. Please try again later.';
          default:
            if (statusCode != null && statusCode >= 500 && statusCode < 600) {
              return 'Server is down. Please try again later.';
            }
            return statusMessage ?? 'Error ${statusCode}: ${error.message}';
        }

      case DioExceptionType.connectionError:
        return 'Server is down. Please try again later.';

      case DioExceptionType.cancel:
        return 'Request cancelled.';

      case DioExceptionType.unknown:
        if (error.message?.contains('SocketException') == true ||
            error.message?.contains('Failed host lookup') == true ||
            error.message?.contains('Connection refused') == true ||
            error.message?.contains('Network is unreachable') == true) {
          return 'Server is down. Please try again later.';
        }
        return error.message ?? 'Unknown error occurred.';

      default:
        return error.message ?? 'An error occurred. Please try again.';
    }
  }

  /// Handle generic errors
  static String handleError(dynamic error) {
    if (error is DioException) {
      return handleDioError(error);
    }
    return error.toString();
  }
}
