import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'follow_model.g.dart';

@JsonSerializable()
class FollowModel {
  final String id;
  final String followerId;
  final String followingId;
  
  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime createdAt;

  FollowModel({
    required this.id,
    required this.followerId,
    required this.followingId,
    required this.createdAt,
  });

  factory FollowModel.fromJson(Map<String, dynamic> json) => _$FollowModelFromJson(json);
  Map<String, dynamic> toJson() => _$FollowModelToJson(this);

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
