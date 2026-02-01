import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'dao/movie_dao.dart';
import 'dao/genre_dao.dart';
import 'dao/movie_detail_dao.dart';
import 'entity/movie_entity.dart';
import 'entity/genre_entity.dart';
import 'entity/movie_detail_entity.dart';

part 'app_database.g.dart';

@Database(version: 3, entities: [MovieEntity, GenreEntity, MovieDetailEntity])
abstract class AppDatabase extends FloorDatabase {
  MovieDao get movieDao;
  GenreDao get genreDao;
  MovieDetailDao get movieDetailDao;
}
