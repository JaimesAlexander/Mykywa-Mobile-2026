import 'package:json_annotation/json_annotation.dart';

part 'topic_model.g.dart';

@JsonSerializable()
class TopicModel {
  final String id;
  final String name;
  final String? iconUrl;
  final String cropId; // Link to parent Crop

  TopicModel({
    required this.id,
    required this.name,
    this.iconUrl,
    required this.cropId,
  });

  factory TopicModel.fromJson(Map<String, dynamic> json) => _$TopicModelFromJson(json);
  Map<String, dynamic> toJson() => _$TopicModelToJson(this);
}
