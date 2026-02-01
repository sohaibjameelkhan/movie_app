import 'package:flutter/foundation.dart';
import 'dart:developer' as developer;
import '../../core/di/service_locator.dart';
import '../../data/models/genre_model.dart';

/// Provider for managing genre list state
class GenreProvider extends ChangeNotifier {
  final _repository = ServiceLocator().movieRepository;

  List<GenreModel> _genres = [];
  bool _isLoading = false;
  String? _error;

  List<GenreModel> get genres => _genres;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;

  /// Load genres from API with caching
  Future<void> loadGenres({bool forceRefresh = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    developer.log(
      '🔄 GenreProvider: Loading genres (forceRefresh=$forceRefresh)...',
      name: 'GenreProvider',
    );

    try {
      _genres = await _repository.getGenreList(forceRefresh: forceRefresh);
      developer.log(
        '✅ GenreProvider: Loaded ${_genres.length} genres',
        name: 'GenreProvider',
      );
      _error = null;
    } catch (e, stackTrace) {
      developer.log(
        '❌ GenreProvider: Error loading genres',
        name: 'GenreProvider',
        error: e,
        stackTrace: stackTrace,
      );
      _error = e.toString();
      // Keep existing genres if available (from cache)
      if (_genres.isEmpty) {
        _genres = [];
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
