import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import '../models/movie.dart';
import '../../data/repositories/movie_repository.dart';
import '../../data/models/movie_model.dart';

/// Change Notifier for movie list state management
class MovieListProvider extends ChangeNotifier {
  final MovieRepository _repository;

  MovieListProvider(this._repository);

  List<Movie> _movies = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;

  List<Movie> get movies => _movies;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  bool get hasError => _error != null;
  bool get hasMore => _hasMore;

  /// Load upcoming movies (first page or refresh)
  Future<void> loadMovies({bool forceRefresh = false}) async {
    developer.log(
      '🎯 loadMovies: Starting - forceRefresh=$forceRefresh',
      name: 'MovieListProvider',
    );
    
    _isLoading = true;
    _error = null;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();

    try {
      developer.log('🎯 Calling repository.getUpcomingMovies...', name: 'MovieListProvider');
      final response = await _repository.getUpcomingMovies(
        page: _currentPage,
        forceRefresh: forceRefresh,
      );
      
      developer.log(
        '✅ loadMovies: Success - ${response.results.length} movies',
        name: 'MovieListProvider',
      );
      
      _movies = response.results.map((m) => _toDomain(m)).toList();
      _totalPages = response.totalPages;
      _currentPage = response.page;
      _hasMore = _currentPage < _totalPages;
      _error = null;
      
      developer.log(
        '✅ State updated - Page: $_currentPage/$_totalPages, HasMore: $_hasMore',
        name: 'MovieListProvider',
      );
    } catch (e, stackTrace) {
      developer.log(
        '❌ loadMovies: Error occurred',
        name: 'MovieListProvider',
        error: e,
        stackTrace: stackTrace,
      );
      _error = e.toString();
      _movies = [];
    } finally {
      _isLoading = false;
      notifyListeners();
      developer.log('🎯 loadMovies: Completed', name: 'MovieListProvider');
    }
  }

  /// Load more movies (next page)
  Future<void> loadMoreMovies() async {
    if (_isLoadingMore || !_hasMore) {
      developer.log(
        '⏭️ loadMoreMovies: Skipped - isLoadingMore=$_isLoadingMore, hasMore=$_hasMore',
        name: 'MovieListProvider',
      );
      return;
    }

    developer.log(
      '🎯 loadMoreMovies: Loading page ${_currentPage + 1}',
      name: 'MovieListProvider',
    );

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      developer.log('🎯 Calling repository.getUpcomingMovies for page $nextPage...', name: 'MovieListProvider');
      final response = await _repository.getUpcomingMovies(page: nextPage);
      
      developer.log(
        '✅ loadMoreMovies: Success - ${response.results.length} new movies',
        name: 'MovieListProvider',
      );
      
      _movies.addAll(response.results.map((m) => _toDomain(m)));
      _currentPage = response.page;
      _totalPages = response.totalPages;
      _hasMore = _currentPage < _totalPages;
      _error = null;
      
      developer.log(
        '✅ State updated - Total movies: ${_movies.length}, Page: $_currentPage/$_totalPages',
        name: 'MovieListProvider',
      );
    } catch (e, stackTrace) {
      developer.log(
        '❌ loadMoreMovies: Error occurred',
        name: 'MovieListProvider',
        error: e,
        stackTrace: stackTrace,
      );
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
      developer.log('🎯 loadMoreMovies: Completed', name: 'MovieListProvider');
    }
  }

  Movie _toDomain(MovieModel model) {
    return Movie(
      id: model.id,
      title: model.title,
      overview: model.overview,
      posterPath: model.posterPath,
      backdropPath: model.backdropPath,
      releaseDate: model.releaseDate,
      voteAverage: model.voteAverage,
      voteCount: model.voteCount,
    );
  }
}
