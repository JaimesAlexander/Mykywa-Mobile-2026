import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

enum UserRole {
  farmer,
  expert,
  admin,
}

@JsonSerializable()
class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? photoURL;
  final String? coverURL;
  final UserRole role;
  final String bio;
  final String activityTitle;
  final String location;
  final double walletBalance;

  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime? createdAt;

  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime? lastLogin;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoURL,
    this.coverURL,
    this.role = UserRole.farmer,
    this.bio = '',
    this.activityTitle = '',
    this.location = '',
    this.walletBalance = 0.0,
    this.createdAt,
    this.lastLogin,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  static DateTime? _timestampFromJson(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    } else if (timestamp is String) {
      return DateTime.parse(timestamp);
    }
    return null;
  }

  static dynamic _timestampToJson(DateTime? date) {
    if (date == null) return null;
    return Timestamp.fromDate(date);
  }
}
