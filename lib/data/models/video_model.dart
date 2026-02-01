import 'package:json_annotation/json_annotation.dart';

part 'video_model.g.dart';

/// Video model for movie trailers
@JsonSerializable(fieldRename: FieldRename.snake)
class VideoModel {
  final String id;
  final String key;
  final String name;
  final String site;
  final String type;

  VideoModel({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.type,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) =>
      _$VideoModelFromJson(json);

  Map<String, dynamic> toJson() => _$VideoModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class VideoResponseModel {
  final List<VideoModel> results;

  VideoResponseModel({required this.results});

  factory VideoResponseModel.fromJson(Map<String, dynamic> json) =>
      _$VideoResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$VideoResponseModelToJson(this);
}
