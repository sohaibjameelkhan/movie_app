import 'package:floor/floor.dart';
import '../entity/movie_entity.dart';

/// Data Access Object for movies
@dao
abstract class MovieDao {
  @Query('SELECT * FROM movies')
  Future<List<MovieEntity>> getAllMovies();

  @Query('SELECT * FROM movies WHERE id = :id')
  Future<MovieEntity?> getMovieById(int id);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertMovie(MovieEntity movie);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertMovies(List<MovieEntity> movies);

  @Query('DELETE FROM movies')
  Future<void> deleteAllMovies();

  @Query('SELECT * FROM movies WHERE title LIKE :query')
  Future<List<MovieEntity>> searchMovies(String query);
}
