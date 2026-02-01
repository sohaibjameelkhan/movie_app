import 'package:floor/floor.dart';

/// Movie detail entity for database storage
@Entity(tableName: 'movie_details')
class MovieDetailEntity {
  @PrimaryKey()
  final int id;
  final String title;
  final String? overview;
  @ColumnInfo(name: 'poster_path')
  final String? posterPath;
  @ColumnInfo(name: 'backdrop_path')
  final String? backdropPath;
  @ColumnInfo(name: 'release_date')
  final String? releaseDate;
  @ColumnInfo(name: 'vote_average')
  final double? voteAverage;
  @ColumnInfo(name: 'vote_count')
  final int? voteCount;
  final int? runtime;
  final String? genres; // JSON string of genres
  @ColumnInfo(name: 'cached_at')
  final int cachedAt;

  MovieDetailEntity({
    required this.id,
    required this.title,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.voteAverage,
    this.voteCount,
    this.runtime,
    this.genres,
    required this.cachedAt,
  });
}
