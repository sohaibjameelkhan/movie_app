// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  MovieDao? _movieDaoInstance;

  GenreDao? _genreDaoInstance;

  MovieDetailDao? _movieDetailDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 3,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `movies` (`id` INTEGER NOT NULL, `title` TEXT NOT NULL, `overview` TEXT, `posterPath` TEXT, `backdropPath` TEXT, `releaseDate` TEXT, `voteAverage` REAL, `voteCount` INTEGER, `cached_at` INTEGER NOT NULL, PRIMARY KEY (`id`))');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `genres` (`id` INTEGER NOT NULL, `name` TEXT NOT NULL, `cached_at` INTEGER NOT NULL, PRIMARY KEY (`id`))');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `movie_details` (`id` INTEGER NOT NULL, `title` TEXT NOT NULL, `overview` TEXT, `poster_path` TEXT, `backdrop_path` TEXT, `release_date` TEXT, `vote_average` REAL, `vote_count` INTEGER, `runtime` INTEGER, `genres` TEXT, `cached_at` INTEGER NOT NULL, PRIMARY KEY (`id`))');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  MovieDao get movieDao {
    return _movieDaoInstance ??= _$MovieDao(database, changeListener);
  }

  @override
  GenreDao get genreDao {
    return _genreDaoInstance ??= _$GenreDao(database, changeListener);
  }

  @override
  MovieDetailDao get movieDetailDao {
    return _movieDetailDaoInstance ??=
        _$MovieDetailDao(database, changeListener);
  }
}

class _$MovieDao extends MovieDao {
  _$MovieDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _movieEntityInsertionAdapter = InsertionAdapter(
            database,
            'movies',
            (MovieEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'overview': item.overview,
                  'posterPath': item.posterPath,
                  'backdropPath': item.backdropPath,
                  'releaseDate': item.releaseDate,
                  'voteAverage': item.voteAverage,
                  'voteCount': item.voteCount,
                  'cached_at': item.cachedAt
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<MovieEntity> _movieEntityInsertionAdapter;

  @override
  Future<List<MovieEntity>> getAllMovies() async {
    return _queryAdapter.queryList('SELECT * FROM movies',
        mapper: (Map<String, Object?> row) => MovieEntity(
            id: row['id'] as int,
            title: row['title'] as String,
            overview: row['overview'] as String?,
            posterPath: row['posterPath'] as String?,
            backdropPath: row['backdropPath'] as String?,
            releaseDate: row['releaseDate'] as String?,
            voteAverage: row['voteAverage'] as double?,
            voteCount: row['voteCount'] as int?,
            cachedAt: row['cached_at'] as int));
  }

  @override
  Future<MovieEntity?> getMovieById(int id) async {
    return _queryAdapter.query('SELECT * FROM movies WHERE id = ?1',
        mapper: (Map<String, Object?> row) => MovieEntity(
            id: row['id'] as int,
            title: row['title'] as String,
            overview: row['overview'] as String?,
            posterPath: row['posterPath'] as String?,
            backdropPath: row['backdropPath'] as String?,
            releaseDate: row['releaseDate'] as String?,
            voteAverage: row['voteAverage'] as double?,
            voteCount: row['voteCount'] as int?,
            cachedAt: row['cached_at'] as int),
        arguments: [id]);
  }

  @override
  Future<void> deleteAllMovies() async {
    await _queryAdapter.queryNoReturn('DELETE FROM movies');
  }

  @override
  Future<List<MovieEntity>> searchMovies(String query) async {
    return _queryAdapter.queryList('SELECT * FROM movies WHERE title LIKE ?1',
        mapper: (Map<String, Object?> row) => MovieEntity(
            id: row['id'] as int,
            title: row['title'] as String,
            overview: row['overview'] as String?,
            posterPath: row['posterPath'] as String?,
            backdropPath: row['backdropPath'] as String?,
            releaseDate: row['releaseDate'] as String?,
            voteAverage: row['voteAverage'] as double?,
            voteCount: row['voteCount'] as int?,
            cachedAt: row['cached_at'] as int),
        arguments: [query]);
  }

  @override
  Future<void> insertMovie(MovieEntity movie) async {
    await _movieEntityInsertionAdapter.insert(
        movie, OnConflictStrategy.replace);
  }

  @override
  Future<void> insertMovies(List<MovieEntity> movies) async {
    await _movieEntityInsertionAdapter.insertList(
        movies, OnConflictStrategy.replace);
  }
}

class _$GenreDao extends GenreDao {
  _$GenreDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _genreEntityInsertionAdapter = InsertionAdapter(
            database,
            'genres',
            (GenreEntity item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'cached_at': item.cachedAt
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<GenreEntity> _genreEntityInsertionAdapter;

  @override
  Future<List<GenreEntity>> getAllGenres() async {
    return _queryAdapter.queryList('SELECT * FROM genres ORDER BY name ASC',
        mapper: (Map<String, Object?> row) => GenreEntity(
            id: row['id'] as int,
            name: row['name'] as String,
            cachedAt: row['cached_at'] as int));
  }

  @override
  Future<GenreEntity?> getGenreById(int id) async {
    return _queryAdapter.query('SELECT * FROM genres WHERE id = ?1',
        mapper: (Map<String, Object?> row) => GenreEntity(
            id: row['id'] as int,
            name: row['name'] as String,
            cachedAt: row['cached_at'] as int),
        arguments: [id]);
  }

  @override
  Future<void> deleteAllGenres() async {
    await _queryAdapter.queryNoReturn('DELETE FROM genres');
  }

  @override
  Future<void> insertGenre(GenreEntity genre) async {
    await _genreEntityInsertionAdapter.insert(
        genre, OnConflictStrategy.replace);
  }

  @override
  Future<void> insertGenres(List<GenreEntity> genres) async {
    await _genreEntityInsertionAdapter.insertList(
        genres, OnConflictStrategy.replace);
  }
}

class _$MovieDetailDao extends MovieDetailDao {
  _$MovieDetailDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _movieDetailEntityInsertionAdapter = InsertionAdapter(
            database,
            'movie_details',
            (MovieDetailEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'overview': item.overview,
                  'poster_path': item.posterPath,
                  'backdrop_path': item.backdropPath,
                  'release_date': item.releaseDate,
                  'vote_average': item.voteAverage,
                  'vote_count': item.voteCount,
                  'runtime': item.runtime,
                  'genres': item.genres,
                  'cached_at': item.cachedAt
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<MovieDetailEntity> _movieDetailEntityInsertionAdapter;

  @override
  Future<MovieDetailEntity?> getMovieDetailById(int id) async {
    return _queryAdapter.query('SELECT * FROM movie_details WHERE id = ?1',
        mapper: (Map<String, Object?> row) => MovieDetailEntity(
            id: row['id'] as int,
            title: row['title'] as String,
            overview: row['overview'] as String?,
            posterPath: row['poster_path'] as String?,
            backdropPath: row['backdrop_path'] as String?,
            releaseDate: row['release_date'] as String?,
            voteAverage: row['vote_average'] as double?,
            voteCount: row['vote_count'] as int?,
            runtime: row['runtime'] as int?,
            genres: row['genres'] as String?,
            cachedAt: row['cached_at'] as int),
        arguments: [id]);
  }

  @override
  Future<void> deleteMovieDetail(int id) async {
    await _queryAdapter.queryNoReturn('DELETE FROM movie_details WHERE id = ?1',
        arguments: [id]);
  }

  @override
  Future<void> deleteAllMovieDetails() async {
    await _queryAdapter.queryNoReturn('DELETE FROM movie_details');
  }

  @override
  Future<void> insertMovieDetail(MovieDetailEntity movieDetail) async {
    await _movieDetailEntityInsertionAdapter.insert(
        movieDetail, OnConflictStrategy.replace);
  }
}
