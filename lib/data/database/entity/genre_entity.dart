import 'package:floor/floor.dart';

/// Genre entity for database storage
@Entity(tableName: 'genres')
class GenreEntity {
  @PrimaryKey()
  final int id;
  final String name;
  @ColumnInfo(name: 'cached_at')
  final int cachedAt;

  GenreEntity({
    required this.id,
    required this.name,
    required this.cachedAt,
  });
}
