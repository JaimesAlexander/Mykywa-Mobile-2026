import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'review_model.g.dart';

@JsonSerializable()
class ReviewModel {
  final String id;
  final String targetId; // User or Product ID being reviewed
  final String authorId;
  final int rating; // 1-5
  final String? comment;
  
  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.targetId,
    required this.authorId,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) => _$ReviewModelFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewModelToJson(this);

  static DateTime _timestampFromJson(dynamic ts) {
    if (ts is Timestamp) {
      return ts.toDate();
    } else if (ts is String) {
      return DateTime.parse(ts);
    }
    return DateTime.now();
  }
  static dynamic _timestampToJson(DateTime? d) => d == null ? null : Timestamp.fromDate(d);
}
