import 'package:flutter/foundation.dart';
import '../../data/repositories/movie_repository.dart';
import '../../data/models/video_model.dart';

/// Change Notifier for video/trailer state management
class VideoProvider extends ChangeNotifier {
  final MovieRepository _repository;

  VideoProvider(this._repository);

  List<VideoModel> _videos = [];
  bool _isLoading = false;
  String? _error;

  List<VideoModel> get videos => _videos;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;

  VideoModel? get firstTrailer {
    return _videos.isNotEmpty ? _videos.first : null;
  }

  /// Load movie videos
  Future<void> loadVideos(int movieId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _videos = await _repository.getMovieVideos(movieId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _videos = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _videos = [];
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
