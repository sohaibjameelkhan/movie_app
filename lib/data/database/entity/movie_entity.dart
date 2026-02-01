import 'package:floor/floor.dart';

/// Movie entity for database storage
@Entity(tableName: 'movies')
class MovieEntity {
  @PrimaryKey()
  final int id;
  final String title;
  final String? overview;
  final String? posterPath;
  final String? backdropPath;
  final String? releaseDate;
  final double? voteAverage;
  final int? voteCount;
  @ColumnInfo(name: 'cached_at')
  final int cachedAt;

  MovieEntity({
    required this.id,
    required this.title,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.voteAverage,
    this.voteCount,
    required this.cachedAt,
  });
}
