import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'post_model.g.dart';

@JsonSerializable()
class PostModel {
  final String id;
  final String authorId;
  final String content;
  final String? imageUrl;
  final String? videoUrl;
  final String? topicId;
  final List<String> hashtags;
  final int likes;
  final int commentCount;
  final int shareCount;
  final String? sharedPostId;

  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime createdAt;

  PostModel({
    required this.id,
    required this.authorId,
    required this.content,
    this.imageUrl,
    this.videoUrl,
    this.topicId,
    this.hashtags = const [],
    this.likes = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.sharedPostId,
    required this.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) =>
      _$PostModelFromJson(json);
  Map<String, dynamic> toJson() => _$PostModelToJson(this);

  static DateTime _timestampFromJson(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    } else if (timestamp is String) {
      return DateTime.parse(timestamp);
    }
    return DateTime.now();
  }

  static dynamic _timestampToJson(DateTime? date) {
    if (date == null) return null;
    return Timestamp.fromDate(date);
  }
}
