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
  final String? audioUrl;
  final String? pdfUrl;
  final String? pdfName;
  final String? topicId;
  final String? cropId;
  final List<String> hashtags;
  final int likes;
  final int commentCount;
  final int shareCount;
  final String? sharedPostId;

  // Reaction counters: fire, heart, thumbsUp, laughing
  @JsonKey(fromJson: _reactionsFromJson, toJson: _reactionsToJson)
  final Map<String, int> reactions;

  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime createdAt;

  PostModel({
    required this.id,
    required this.authorId,
    required this.content,
    this.imageUrl,
    this.videoUrl,
    this.audioUrl,
    this.pdfUrl,
    this.pdfName,
    this.topicId,
    this.cropId,
    this.hashtags = const [],
    this.likes = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.sharedPostId,
    this.reactions = const {},
    required this.createdAt,
  });

  /// Total reaction count across all types.
  int get totalReactions =>
      reactions.values.fold(0, (total, val) => total + val);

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

  static Map<String, int> _reactionsFromJson(dynamic json) {
    if (json == null) return {};
    if (json is Map) {
      return json.map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
    }
    return {};
  }

  static Map<String, dynamic> _reactionsToJson(Map<String, int> reactions) {
    return reactions.map((k, v) => MapEntry(k, v));
  }
}
