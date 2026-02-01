import 'dart:developer' as developer;

import 'dart:convert';
import '../api/movie_api_service.dart';
import '../database/dao/movie_dao.dart';
import '../database/dao/genre_dao.dart';
import '../database/dao/movie_detail_dao.dart';
import '../database/entity/movie_entity.dart';
import '../database/entity/genre_entity.dart';
import '../database/entity/movie_detail_entity.dart';
import '../models/genre_model.dart';
import '../models/movie_detail_model.dart';
import '../models/movie_model.dart';
import '../models/movie_response_model.dart';
import '../models/video_model.dart';

/// Repository for movie data (handles API and cache)
class MovieRepository {
  final MovieApiService _apiService;
  final MovieDao _movieDao;
  final GenreDao _genreDao;
  final MovieDetailDao _movieDetailDao;

  MovieRepository(
    this._apiService,
    this._movieDao,
    this._genreDao,
    this._movieDetailDao,
  );

  /// Get upcoming movies with pagination and caching
  Future<MovieResponseModel> getUpcomingMovies({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    developer.log(
      '📦 getUpcomingMovies: Page=$page, ForceRefresh=$forceRefresh',
      name: 'MovieRepository',
    );

    try {
      // Only use cache for first page and if not forcing refresh
      if (page == 1 && !forceRefresh) {
        developer.log('💾 Checking cache...', name: 'MovieRepository');
        final cachedMovies = await _movieDao.getAllMovies();
        if (cachedMovies.isNotEmpty) {
          developer.log(
            '✅ Found ${cachedMovies.length} cached movies',
            name: 'MovieRepository',
          );
          return MovieResponseModel(
            page: 1,
            results: cachedMovies.map((e) => _entityToModel(e)).toList(),
            totalPages: 1,
            totalResults: cachedMovies.length,
          );
        }
        developer.log('💾 No cached movies found', name: 'MovieRepository');
      }

      developer.log('🌐 Fetching from API...', name: 'MovieRepository');
      final response = await _apiService.getUpcomingMovies(page: page);
      final movies = response.results;
      developer.log(
        '✅ Received ${movies.length} movies from API',
        name: 'MovieRepository',
      );

      // Cache movies (only first page to avoid duplicates)
      if (page == 1) {
        developer.log('💾 Caching movies...', name: 'MovieRepository');
        final entities = movies.map((movie) => _modelToEntity(movie)).toList();
        await _movieDao.insertMovies(entities);
        developer.log('✅ Movies cached successfully', name: 'MovieRepository');
      }

      return response;
    } catch (e, stackTrace) {
      developer.log(
        '❌ getUpcomingMovies: Error occurred',
        name: 'MovieRepository',
        error: e,
        stackTrace: stackTrace,
      );

      // Return cached data if API fails (only for first page)
      if (page == 1) {
        developer.log(
          '💾 Attempting to return cached data...',
          name: 'MovieRepository',
        );
        try {
          final cachedMovies = await _movieDao.getAllMovies();
          if (cachedMovies.isNotEmpty) {
            developer.log(
              '✅ Returning ${cachedMovies.length} cached movies',
              name: 'MovieRepository',
            );
            return MovieResponseModel(
              page: 1,
              results: cachedMovies.map((e) => _entityToModel(e)).toList(),
              totalPages: 1,
              totalResults: cachedMovies.length,
            );
          }
        } catch (cacheError) {
          developer.log(
            '❌ Failed to get cached data',
            name: 'MovieRepository',
            error: cacheError,
          );
        }
      }
      rethrow;
    }
  }

  /// Get movie details with caching
  Future<MovieDetailModel> getMovieDetails(
    int movieId, {
    bool forceRefresh = false,
  }) async {
    developer.log(
      '📦 getMovieDetails: movieId=$movieId, ForceRefresh=$forceRefresh',
      name: 'MovieRepository',
    );

    try {
      // Check cache first if not forcing refresh
      if (!forceRefresh) {
        developer.log('💾 Checking cache...', name: 'MovieRepository');
        final cachedDetail = await _movieDetailDao.getMovieDetailById(movieId);
        if (cachedDetail != null) {
          developer.log(
            '✅ Found cached movie detail: ${cachedDetail.title}',
            name: 'MovieRepository',
          );
          return _entityToDetailModel(cachedDetail);
        }
        developer.log('💾 No cached movie detail found', name: 'MovieRepository');
      }

      developer.log('🌐 Fetching from API...', name: 'MovieRepository');
      final details = await _apiService.getMovieDetails(movieId);
      developer.log(
        '✅ Received movie details from API: ${details.title}',
        name: 'MovieRepository',
      );

      // Cache movie details
      developer.log('💾 Caching movie details...', name: 'MovieRepository');
      final entity = _detailModelToEntity(details);
      await _movieDetailDao.insertMovieDetail(entity);
      developer.log('✅ Movie details cached successfully', name: 'MovieRepository');

      return details;
    } catch (e, stackTrace) {
      developer.log(
        '❌ getMovieDetails: Error occurred',
        name: 'MovieRepository',
        error: e,
        stackTrace: stackTrace,
      );

      // Return cached data if API fails
      developer.log(
        '💾 Attempting to return cached data...',
        name: 'MovieRepository',
      );
      try {
        final cachedDetail = await _movieDetailDao.getMovieDetailById(movieId);
        if (cachedDetail != null) {
          developer.log(
            '✅ Returning cached movie detail',
            name: 'MovieRepository',
          );
          return _entityToDetailModel(cachedDetail);
        }
      } catch (cacheError) {
        developer.log(
          '❌ Failed to get cached data',
          name: 'MovieRepository',
          error: cacheError,
        );
      }
      rethrow;
    }
  }

  /// Get movie videos
  Future<List<VideoModel>> getMovieVideos(int movieId) async {
    developer.log(
      '📦 getMovieVideos: movieId=$movieId',
      name: 'MovieRepository',
    );
    try {
      final response = await _apiService.getMovieVideos(movieId);
      final trailers = response.results
          .where((video) => video.site == 'YouTube' && video.type == 'Trailer')
          .toList();
      developer.log(
        '✅ getMovieVideos: Found ${trailers.length} trailers',
        name: 'MovieRepository',
      );
      return trailers;
    } catch (e, stackTrace) {
      developer.log(
        '❌ getMovieVideos: Error',
        name: 'MovieRepository',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Search movies with pagination
  Future<MovieResponseModel> searchMovies(String query, {int page = 1}) async {
    developer.log(
      '📦 searchMovies: query="$query", page=$page',
      name: 'MovieRepository',
    );
    try {
      final response = await _apiService.searchMovies(query, page: page);
      developer.log(
        '✅ searchMovies: Found ${response.results.length} results',
        name: 'MovieRepository',
      );
      return response;
    } catch (e, stackTrace) {
      developer.log(
        '❌ searchMovies: Error',
        name: 'MovieRepository',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Get genre list with caching
  Future<List<GenreModel>> getGenreList({bool forceRefresh = false}) async {
    developer.log(
      '📦 getGenreList: ForceRefresh=$forceRefresh',
      name: 'MovieRepository',
    );

    try {
      // Check cache first if not forcing refresh
      if (!forceRefresh) {
        developer.log('💾 Checking cache...', name: 'MovieRepository');
        final cachedGenres = await _genreDao.getAllGenres();
        if (cachedGenres.isNotEmpty) {
          developer.log(
            '✅ Found ${cachedGenres.length} cached genres',
            name: 'MovieRepository',
          );
          return cachedGenres.map((e) => _entityToGenreModel(e)).toList();
        }
        developer.log('💾 No cached genres found', name: 'MovieRepository');
      }

      developer.log('🌐 Fetching from API...', name: 'MovieRepository');
      final response = await _apiService.getGenreList();
      final genres = response.genres;
      developer.log(
        '✅ Received ${genres.length} genres from API',
        name: 'MovieRepository',
      );

      // Cache genres
      developer.log('💾 Caching genres...', name: 'MovieRepository');
      final entities = genres.map((genre) => _genreModelToEntity(genre)).toList();
      await _genreDao.insertGenres(entities);
      developer.log('✅ Genres cached successfully', name: 'MovieRepository');

      return genres;
    } catch (e, stackTrace) {
      developer.log(
        '❌ getGenreList: Error occurred',
        name: 'MovieRepository',
        error: e,
        stackTrace: stackTrace,
      );

      // Return cached data if API fails
      developer.log(
        '💾 Attempting to return cached data...',
        name: 'MovieRepository',
      );
      try {
        final cachedGenres = await _genreDao.getAllGenres();
        if (cachedGenres.isNotEmpty) {
          developer.log(
            '✅ Returning ${cachedGenres.length} cached genres',
            name: 'MovieRepository',
          );
          return cachedGenres.map((e) => _entityToGenreModel(e)).toList();
        }
      } catch (cacheError) {
        developer.log(
          '❌ Failed to get cached data',
          name: 'MovieRepository',
          error: cacheError,
        );
      }
      rethrow;
    }
  }

  GenreEntity _genreModelToEntity(GenreModel model) {
    return GenreEntity(
      id: model.id,
      name: model.name,
      cachedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  GenreModel _entityToGenreModel(GenreEntity entity) {
    return GenreModel(
      id: entity.id,
      name: entity.name,
    );
  }

  MovieEntity _modelToEntity(MovieModel model) {
    return MovieEntity(
      id: model.id,
      title: model.title,
      overview: model.overview,
      posterPath: model.posterPath,
      backdropPath: model.backdropPath,
      releaseDate: model.releaseDate,
      voteAverage: model.voteAverage,
      voteCount: model.voteCount,
      cachedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  MovieModel _entityToModel(MovieEntity entity) {
    return MovieModel(
      id: entity.id,
      title: entity.title,
      overview: entity.overview,
      posterPath: entity.posterPath,
      backdropPath: entity.backdropPath,
      releaseDate: entity.releaseDate,
      voteAverage: entity.voteAverage,
      voteCount: entity.voteCount,
    );
  }

  MovieDetailEntity _detailModelToEntity(MovieDetailModel model) {
    return MovieDetailEntity(
      id: model.id,
      title: model.title,
      overview: model.overview,
      posterPath: model.posterPath,
      backdropPath: model.backdropPath,
      releaseDate: model.releaseDate,
      voteAverage: model.voteAverage,
      voteCount: model.voteCount,
      runtime: model.runtime,
      genres: model.genres != null
          ? jsonEncode(model.genres!.map((g) => g.toJson()).toList())
          : null,
      cachedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  MovieDetailModel _entityToDetailModel(MovieDetailEntity entity) {
    List<Genre>? genresList;
    if (entity.genres != null) {
      try {
        final genresJson = jsonDecode(entity.genres!) as List;
        genresList = genresJson
            .map((g) => Genre.fromJson(g as Map<String, dynamic>))
            .toList();
      } catch (e) {
        developer.log(
          '❌ Failed to parse genres from cache',
          name: 'MovieRepository',
          error: e,
        );
      }
    }

    return MovieDetailModel(
      id: entity.id,
      title: entity.title,
      overview: entity.overview,
      posterPath: entity.posterPath,
      backdropPath: entity.backdropPath,
      releaseDate: entity.releaseDate,
      voteAverage: entity.voteAverage,
      voteCount: entity.voteCount,
      runtime: entity.runtime,
      genres: genresList,
    );
  }
}
