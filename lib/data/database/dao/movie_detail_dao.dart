import 'package:floor/floor.dart';
import '../entity/movie_detail_entity.dart';

/// Data Access Object for movie details
@dao
abstract class MovieDetailDao {
  @Query('SELECT * FROM movie_details WHERE id = :id')
  Future<MovieDetailEntity?> getMovieDetailById(int id);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertMovieDetail(MovieDetailEntity movieDetail);

  @Query('DELETE FROM movie_details WHERE id = :id')
  Future<void> deleteMovieDetail(int id);

  @Query('DELETE FROM movie_details')
  Future<void> deleteAllMovieDetails();
}
