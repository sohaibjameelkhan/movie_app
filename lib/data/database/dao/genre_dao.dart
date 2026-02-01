import 'package:floor/floor.dart';
import '../entity/genre_entity.dart';

/// Data Access Object for genres
@dao
abstract class GenreDao {
  @Query('SELECT * FROM genres ORDER BY name ASC')
  Future<List<GenreEntity>> getAllGenres();

  @Query('SELECT * FROM genres WHERE id = :id')
  Future<GenreEntity?> getGenreById(int id);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertGenre(GenreEntity genre);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertGenres(List<GenreEntity> genres);

  @Query('DELETE FROM genres')
  Future<void> deleteAllGenres();
}
