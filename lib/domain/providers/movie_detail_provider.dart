import 'package:flutter/foundation.dart';
import '../models/movie_detail.dart';
import '../../data/repositories/movie_repository.dart';
import '../../data/models/movie_detail_model.dart';

/// Change Notifier for movie detail state management
class MovieDetailProvider extends ChangeNotifier {
  final MovieRepository _repository;

  MovieDetailProvider(this._repository);

  MovieDetail? _movieDetail;
  bool _isLoading = false;
  String? _error;

  MovieDetail? get movieDetail => _movieDetail;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;

  /// Load movie details with caching
  Future<void> loadMovieDetails(int movieId, {bool forceRefresh = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final detail = await _repository.getMovieDetails(
        movieId,
        forceRefresh: forceRefresh,
      );
      _movieDetail = _toDomain(detail);
      _error = null;
    } catch (e) {
      _error = e.toString();
      // Keep existing detail if available (from cache)
      if (_movieDetail == null) {
        _movieDetail = null;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _movieDetail = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  MovieDetail _toDomain(MovieDetailModel model) {
    return MovieDetail(
      id: model.id,
      title: model.title,
      overview: model.overview,
      posterPath: model.posterPath,
      backdropPath: model.backdropPath,
      releaseDate: model.releaseDate,
      voteAverage: model.voteAverage,
      voteCount: model.voteCount,
      runtime: model.runtime,
      genres: model.genres?.map((g) => g.name).toList() ?? [],
      tagline: model.tagline,
    );
  }
}
