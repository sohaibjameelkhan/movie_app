import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/api_constants.dart';
import '../../core/utils/api_error_handler.dart';
import '../models/genre_model.dart';
import '../models/movie_detail_model.dart';
import '../models/movie_response_model.dart';
import '../models/video_model.dart';

/// ANSI color codes for terminal output
class _ApiColors {
  static const String green = '\x1B[32m';
  static const String reset = '\x1B[0m';
  static const String red = '\x1B[31m';
}

/// API service for movie data
class MovieApiService {
  final Dio _dio;

  MovieApiService(this._dio);

  /// Fetch upcoming movies with pagination
  Future<MovieResponseModel> getUpcomingMovies({int page = 1}) async {
    // Check connectivity first
    await ApiErrorHandler.checkConnectivity();

    final url = ApiConstants.upcomingMovies();
    final params = {'api_key': ApiConstants.apiKey, 'page': page};

    // Print in green
    print(
      '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
    );
    print(
      '${_ApiColors.green}📡 API CALL: getUpcomingMovies${_ApiColors.reset}',
    );
    print(
      '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
    );
    print('${_ApiColors.green}🌐 URL: $url${_ApiColors.reset}');
    print('${_ApiColors.green}📤 Parameters: $params${_ApiColors.reset}');
    print('${_ApiColors.green}📄 Page: $page${_ApiColors.reset}');

    developer.log(
      '📡 getUpcomingMovies: Starting request',
      name: 'MovieApiService',
    );
    developer.log('📡 URL: $url', name: 'MovieApiService');
    developer.log('📡 Page: $page', name: 'MovieApiService');

    try {
      final response = await _dio.get(url, queryParameters: params);

      // Print response in green
      if (kDebugMode) {
        print(
          '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
        );
      }
      if (kDebugMode) {
        print(
          '${_ApiColors.green}✅ API RESPONSE: getUpcomingMovies${_ApiColors.reset}',
        );
      }
      if (kDebugMode) {
        print(
          '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
        );
      }
      if (kDebugMode) {
        print(
          '${_ApiColors.green}📊 Status Code: ${response.statusCode}${_ApiColors.reset}',
        );
      }
      if (kDebugMode) {
        print(
          '${_ApiColors.green}📥 Response Data: ${response.data}${_ApiColors.reset}',
        );
      }
      if (kDebugMode) {
        print(
          '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}\n',
        );
      }

      developer.log(
        '✅ getUpcomingMovies: Success - Status: ${response.statusCode}',
        name: 'MovieApiService',
      );
      developer.log(
        '✅ Response data keys: ${response.data?.keys}',
        name: 'MovieApiService',
      );

      final model = MovieResponseModel.fromJson(response.data);
      developer.log(
        '✅ Parsed ${model.results.length} movies from page ${model.page}',
        name: 'MovieApiService',
      );

      return model;
    } on DioException catch (e) {
      final errorMessage = ApiErrorHandler.handleDioError(e);
      // Print error in red
      if (kDebugMode) {
        print(
          '${_ApiColors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
        );
      }
      if (kDebugMode) {
        print(
          '${_ApiColors.red}❌ API ERROR: getUpcomingMovies${_ApiColors.reset}',
        );
      }
      if (kDebugMode) {
        print(
          '${_ApiColors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
        );
      }
      if (kDebugMode) {
        print(
          '${_ApiColors.red}📊 Status Code: ${e.response?.statusCode ?? 'N/A'}${_ApiColors.reset}',
        );
      }
      if (kDebugMode) {
        print(
          '${_ApiColors.red}📥 Error Response: ${e.response?.data ?? e.message}${_ApiColors.reset}',
        );
      }
      if (kDebugMode) {
        print(
          '${_ApiColors.red}💬 Error Message: $errorMessage${_ApiColors.reset}',
        );
      }
      if (kDebugMode) {
        print(
          '${_ApiColors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}\n',
        );
      }

      developer.log(
        '❌ getUpcomingMovies: DioException',
        name: 'MovieApiService',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(errorMessage);
    } catch (e, stackTrace) {
      final errorMessage = ApiErrorHandler.handleError(e);
      print(
        '${_ApiColors.red}❌ Unexpected Error: $errorMessage${_ApiColors.reset}\n',
      );
      developer.log(
        '❌ getUpcomingMovies: Unexpected error',
        name: 'MovieApiService',
        error: e,
        stackTrace: stackTrace,
      );
      throw Exception(errorMessage);
    }
  }

  /// Fetch movie details with API key
  Future<MovieDetailModel> getMovieDetails(int movieId) async {
    // Check connectivity first
    await ApiErrorHandler.checkConnectivity();

    final url = ApiConstants.movieDetails(movieId);
    final params = {'api_key': ApiConstants.apiKey, 'language': 'en-US'};

    print(
      '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
    );
    print('${_ApiColors.green}📡 API CALL: getMovieDetails${_ApiColors.reset}');
    print(
      '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
    );
    print('${_ApiColors.green}🌐 URL: $url${_ApiColors.reset}');
    print('${_ApiColors.green}📤 Parameters: $params${_ApiColors.reset}');
    print('${_ApiColors.green}🎬 Movie ID: $movieId${_ApiColors.reset}');
    print('${_ApiColors.green}🔑 Using API Key${_ApiColors.reset}');

    developer.log(
      '📡 getMovieDetails: Starting request for movieId: $movieId',
      name: 'MovieApiService',
    );
    developer.log('📡 URL: $url', name: 'MovieApiService');

    try {
      final response = await _dio.get(url, queryParameters: params);

      print(
        '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}✅ API RESPONSE: getMovieDetails${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}📊 Status Code: ${response.statusCode}${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}📥 Response Data: ${response.data}${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}\n',
      );

      developer.log(
        '✅ getMovieDetails: Success - Status: ${response.statusCode}',
        name: 'MovieApiService',
      );

      final model = MovieDetailModel.fromJson(response.data);
      developer.log(
        '✅ Parsed movie details: ${model.title}',
        name: 'MovieApiService',
      );

      return model;
    } on DioException catch (e) {
      final errorMessage = ApiErrorHandler.handleDioError(e);
      print(
        '${_ApiColors.red}❌ API ERROR: getMovieDetails - Status: ${e.response?.statusCode ?? 'N/A'}, Error: $errorMessage${_ApiColors.reset}\n',
      );
      developer.log(
        '❌ getMovieDetails: DioException',
        name: 'MovieApiService',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(errorMessage);
    } catch (e, stackTrace) {
      final errorMessage = ApiErrorHandler.handleError(e);
      print(
        '${_ApiColors.red}❌ Unexpected Error: $errorMessage${_ApiColors.reset}\n',
      );
      developer.log(
        '❌ getMovieDetails: Unexpected error',
        name: 'MovieApiService',
        error: e,
        stackTrace: stackTrace,
      );
      throw Exception(errorMessage);
    }
  }

  /// Fetch movie videos (trailers)
  Future<VideoResponseModel> getMovieVideos(int movieId) async {
    await ApiErrorHandler.checkConnectivity();

    final url = ApiConstants.movieVideos(movieId);
    final params = {'api_key': ApiConstants.apiKey};

    print(
      '${_ApiColors.green}📡 API CALL: getMovieVideos - URL: $url, Movie ID: $movieId${_ApiColors.reset}',
    );

    developer.log(
      '📡 getMovieVideos: Starting request for movieId: $movieId',
      name: 'MovieApiService',
    );
    developer.log('📡 URL: $url', name: 'MovieApiService');

    try {
      final response = await _dio.get(url, queryParameters: params);

      print(
        '${_ApiColors.green}✅ API RESPONSE: getMovieVideos - Status: ${response.statusCode}${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}📥 Response: ${response.data}${_ApiColors.reset}\n',
      );

      developer.log(
        '✅ getMovieVideos: Success - Status: ${response.statusCode}',
        name: 'MovieApiService',
      );

      final model = VideoResponseModel.fromJson(response.data);
      developer.log(
        '✅ Parsed ${model.results.length} videos',
        name: 'MovieApiService',
      );

      return model;
    } on DioException catch (e) {
      final errorMessage = ApiErrorHandler.handleDioError(e);
      print(
        '${_ApiColors.red}❌ API ERROR: getMovieVideos - Status: ${e.response?.statusCode ?? 'N/A'}, Error: $errorMessage${_ApiColors.reset}\n',
      );
      developer.log(
        '❌ getMovieVideos: DioException',
        name: 'MovieApiService',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(errorMessage);
    } catch (e, stackTrace) {
      final errorMessage = ApiErrorHandler.handleError(e);
      print(
        '${_ApiColors.red}❌ Unexpected Error: $errorMessage${_ApiColors.reset}\n',
      );
      developer.log(
        '❌ getMovieVideos: Unexpected error',
        name: 'MovieApiService',
        error: e,
        stackTrace: stackTrace,
      );
      throw Exception(errorMessage);
    }
  }

  /// Search movies with pagination
  Future<MovieResponseModel> searchMovies(String query, {int page = 1}) async {
    await ApiErrorHandler.checkConnectivity();

    final url = ApiConstants.searchMovies(query);
    final params = {'api_key': ApiConstants.apiKey, 'page': page};

    print(
      '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
    );
    print('${_ApiColors.green}📡 API CALL: searchMovies${_ApiColors.reset}');
    print(
      '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
    );
    print('${_ApiColors.green}🌐 URL: $url${_ApiColors.reset}');
    print('${_ApiColors.green}📤 Parameters: $params${_ApiColors.reset}');
    print('${_ApiColors.green}🔍 Query: $query${_ApiColors.reset}');
    print('${_ApiColors.green}📄 Page: $page${_ApiColors.reset}');

    developer.log('📡 searchMovies: Starting request', name: 'MovieApiService');
    developer.log('📡 URL: $url', name: 'MovieApiService');
    developer.log('📡 Query: $query, Page: $page', name: 'MovieApiService');

    try {
      final response = await _dio.get(url, queryParameters: params);

      print(
        '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}✅ API RESPONSE: searchMovies${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}📊 Status Code: ${response.statusCode}${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}📥 Response Data: ${response.data}${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}\n',
      );

      developer.log(
        '✅ searchMovies: Success - Status: ${response.statusCode}',
        name: 'MovieApiService',
      );

      final model = MovieResponseModel.fromJson(response.data);
      developer.log(
        '✅ Found ${model.results.length} movies for query: $query',
        name: 'MovieApiService',
      );

      return model;
    } on DioException catch (e) {
      final errorMessage = ApiErrorHandler.handleDioError(e);
      print(
        '${_ApiColors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
      );
      print('${_ApiColors.red}❌ API ERROR: searchMovies${_ApiColors.reset}');
      print(
        '${_ApiColors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.red}📊 Status Code: ${e.response?.statusCode ?? 'N/A'}${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.red}📥 Error Response: ${e.response?.data ?? e.message}${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.red}💬 Error Message: $errorMessage${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}\n',
      );

      developer.log(
        '❌ searchMovies: DioException',
        name: 'MovieApiService',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(errorMessage);
    } catch (e, stackTrace) {
      final errorMessage = ApiErrorHandler.handleError(e);
      print(
        '${_ApiColors.red}❌ Unexpected Error: $errorMessage${_ApiColors.reset}\n',
      );
      developer.log(
        '❌ searchMovies: Unexpected error',
        name: 'MovieApiService',
        error: e,
        stackTrace: stackTrace,
      );
      throw Exception(errorMessage);
    }
  }

  /// Fetch genre list
  Future<GenreResponseModel> getGenreList() async {
    // Check connectivity first
    await ApiErrorHandler.checkConnectivity();

    final url = ApiConstants.genreList();
    final params = {'api_key': ApiConstants.apiKey, 'language': 'en'};

    print(
      '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
    );
    print('${_ApiColors.green}📡 API CALL: getGenreList${_ApiColors.reset}');
    print(
      '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
    );
    print('${_ApiColors.green}🌐 URL: $url${_ApiColors.reset}');
    print('${_ApiColors.green}📤 Parameters: $params${_ApiColors.reset}');

    developer.log('📡 getGenreList: Starting request', name: 'MovieApiService');
    developer.log('📡 URL: $url', name: 'MovieApiService');

    try {
      final response = await _dio.get(url, queryParameters: params);

      print(
        '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}✅ API RESPONSE: getGenreList${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}📊 Status Code: ${response.statusCode}${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}📥 Response Data: ${response.data}${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.green}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}\n',
      );

      developer.log(
        '✅ getGenreList: Success - Status: ${response.statusCode}',
        name: 'MovieApiService',
      );
      final model = GenreResponseModel.fromJson(response.data);
      developer.log(
        '✅ Parsed ${model.genres.length} genres',
        name: 'MovieApiService',
      );

      return model;
    } on DioException catch (e) {
      final errorMessage = ApiErrorHandler.handleDioError(e);
      print(
        '${_ApiColors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
      );
      print('${_ApiColors.red}❌ API ERROR: getGenreList${_ApiColors.reset}');
      print(
        '${_ApiColors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.red}📊 Status Code: ${e.response?.statusCode ?? 'N/A'}${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.red}📥 Error Response: ${e.response?.data ?? e.message}${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.red}💬 Error Message: $errorMessage${_ApiColors.reset}',
      );
      print(
        '${_ApiColors.red}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${_ApiColors.reset}\n',
      );

      developer.log(
        '❌ getGenreList: DioException',
        name: 'MovieApiService',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(errorMessage);
    } catch (e, stackTrace) {
      final errorMessage = ApiErrorHandler.handleError(e);
      print(
        '${_ApiColors.red}❌ Unexpected Error: $errorMessage${_ApiColors.reset}\n',
      );
      developer.log(
        '❌ getGenreList: Unexpected error',
        name: 'MovieApiService',
        error: e,
        stackTrace: stackTrace,
      );
      throw Exception(errorMessage);
    }
  }
}
