import 'package:flutter/foundation.dart';
import '../models/movie.dart';
import '../../data/repositories/movie_repository.dart';
import '../../data/models/movie_model.dart';

/// Change Notifier for movie search state management
class MovieSearchProvider extends ChangeNotifier {
  final MovieRepository _repository;

  MovieSearchProvider(this._repository);

  List<Movie> _searchResults = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  String _query = '';
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = false;

  List<Movie> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  bool get hasError => _error != null;
  String get query => _query;
  bool get hasMore => _hasMore;

  /// Search movies
  Future<void> searchMovies(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      _query = '';
      _currentPage = 1;
      _hasMore = false;
      notifyListeners();
      return;
    }

    _query = query;
    _isLoading = true;
    _error = null;
    _currentPage = 1;
    _hasMore = false;
    notifyListeners();

    try {
      final response = await _repository.searchMovies(query, page: 1);
      _searchResults = response.results.map((m) => _toDomain(m)).toList();
      _totalPages = response.totalPages;
      _currentPage = response.page;
      _hasMore = _currentPage < _totalPages;
      _error = null;
    } catch (e) {
      _error = e.toString();
      _searchResults = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load more search results
  Future<void> loadMoreSearchResults() async {
    if (_isLoadingMore || !_hasMore || _query.isEmpty) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final response = await _repository.searchMovies(_query, page: nextPage);
      
      _searchResults.addAll(response.results.map((m) => _toDomain(m)));
      _currentPage = response.page;
      _totalPages = response.totalPages;
      _hasMore = _currentPage < _totalPages;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    _query = '';
    _error = null;
    _currentPage = 1;
    _hasMore = false;
    notifyListeners();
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
