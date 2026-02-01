/// API constants for The Movie DB

class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.themoviedb.org/3';
  // TMDB API Key
  static const String apiKey = '794fdfb0a400df352a4a5fc8f3a025da';
  // TMDB Bearer Token
  static const String bearerToken =
      'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiJlMjU0ODJiNjA5YTBjMjAwODc0NWI4NmMxMmFkOTc0OSIsIm5iZiI6MTcwMjE5NDI1Ny40NjQsInN1YiI6IjY1NzU2YzUxZTkzZTk1MDBjNjk0OGExZCIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ._vE5I9O5gbaX3rrMWsw_-IWSk-FYYWHDwnM2Mg7hJAM';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String youtubeBaseUrl = 'https://www.youtube.com/watch?v=';

  static String upcomingMovies() => '$baseUrl/movie/upcoming';
  static String movieDetails(int movieId) => '$baseUrl/movie/$movieId';
  static String movieImages(int movieId) => '$baseUrl/movie/$movieId/images';
  static String movieVideos(int movieId) => '$baseUrl/movie/$movieId/videos';
  static String searchMovies(String query) =>
      '$baseUrl/search/movie?query=$query';
  static String genreList() => '$baseUrl/genre/movie/list';
}
