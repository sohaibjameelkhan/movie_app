import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:floor/floor.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../data/api/movie_api_service.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/movie_repository.dart';
import '../../domain/providers/movie_list_provider.dart';
import '../../domain/providers/movie_detail_provider.dart';
import '../../domain/providers/movie_search_provider.dart';
import '../../domain/providers/video_provider.dart';
import '../../domain/providers/genre_provider.dart';
import '../utils/api_logger.dart';

/// Service locator for dependency injection
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  AppDatabase? _database;
  MovieRepository? _movieRepository;
  MovieListProvider? _movieListProvider;
  MovieDetailProvider? _movieDetailProvider;
  MovieSearchProvider? _movieSearchProvider;
  VideoProvider? _videoProvider;
  GenreProvider? _genreProvider;

  /// Initialize all dependencies
  Future<void> init() async {
    developer.log('🚀 Initializing ServiceLocator...', name: 'ServiceLocator');
    
    // Initialize database
    try {
      developer.log('💾 Initializing database...', name: 'ServiceLocator');
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final dbPath = path.join(documentsDirectory.path, 'movie_app.db');
      developer.log('💾 Database path: $dbPath', name: 'ServiceLocator');
      _database = await $FloorAppDatabase
          .databaseBuilder(dbPath)
          .addMigrations([
            // Migration from version 1 to 2: Add genres table
            Migration(1, 2, (database) async {
              await database.execute(
                'CREATE TABLE IF NOT EXISTS `genres` (`id` INTEGER NOT NULL, `name` TEXT NOT NULL, `cached_at` INTEGER NOT NULL, PRIMARY KEY (`id`))',
              );
            }),
            // Migration from version 2 to 3: Add movie_details table
            Migration(2, 3, (database) async {
              await database.execute(
                'CREATE TABLE IF NOT EXISTS `movie_details` (`id` INTEGER NOT NULL, `title` TEXT NOT NULL, `overview` TEXT, `poster_path` TEXT, `backdrop_path` TEXT, `release_date` TEXT, `vote_average` REAL, `vote_count` INTEGER, `runtime` INTEGER, `genres` TEXT, `cached_at` INTEGER NOT NULL, PRIMARY KEY (`id`))',
              );
            }),
          ])
          .build();
      developer.log('✅ Database initialized successfully', name: 'ServiceLocator');
    } catch (e, stackTrace) {
      developer.log(
        '❌ Database initialization failed',
        name: 'ServiceLocator',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }

    // Initialize Dio with logging
    developer.log('🔧 Initializing Dio client...', name: 'ServiceLocator');
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));
    
    // Add logging interceptor
    dio.interceptors.add(ApiLoggerInterceptor());
    developer.log('✅ Dio client initialized with logging', name: 'ServiceLocator');

    // Initialize API service
    developer.log('🌐 Initializing API service...', name: 'ServiceLocator');
    final apiService = MovieApiService(dio);
    developer.log('✅ API service initialized', name: 'ServiceLocator');

    // Initialize repository
    developer.log('📦 Initializing repository...', name: 'ServiceLocator');
    _movieRepository = MovieRepository(
      apiService,
      _database!.movieDao,
      _database!.genreDao,
      _database!.movieDetailDao,
    );
    developer.log('✅ Repository initialized', name: 'ServiceLocator');

    // Initialize providers
    developer.log('🎯 Initializing providers...', name: 'ServiceLocator');
    _movieListProvider = MovieListProvider(_movieRepository!);
    _movieDetailProvider = MovieDetailProvider(_movieRepository!);
    _movieSearchProvider = MovieSearchProvider(_movieRepository!);
    _videoProvider = VideoProvider(_movieRepository!);
    _genreProvider = GenreProvider();
    developer.log('✅ All providers initialized', name: 'ServiceLocator');
    developer.log('🎉 ServiceLocator initialization complete!', name: 'ServiceLocator');
  }

  MovieListProvider get movieListProvider => _movieListProvider!;
  MovieDetailProvider get movieDetailProvider => _movieDetailProvider!;
  MovieSearchProvider get movieSearchProvider => _movieSearchProvider!;
  VideoProvider get videoProvider => _videoProvider!;
  GenreProvider get genreProvider => _genreProvider!;
  MovieRepository get movieRepository => _movieRepository!;
}
