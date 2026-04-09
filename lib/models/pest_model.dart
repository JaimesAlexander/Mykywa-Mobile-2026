import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pest_model.g.dart';

@JsonSerializable()
class PestModel {
  final String id;
  final String name;
  final String scientificName;
  final String description;
  final String imageUrl;
  final String? associatedCropId;
  final String? cloneFromId;

  // Detailed fields
  final String symptoms;
  final String treatment;
  final String prevention;

  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime? createdAt;

  final String? createdBy;

  PestModel({
    required this.id,
    required this.name,
    this.scientificName = '',
    required this.description,
    required this.imageUrl,
    this.associatedCropId,
    this.cloneFromId,
    this.symptoms = '',
    this.treatment = '',
    this.prevention = '',
    this.createdAt,
    this.createdBy,
  });

  factory PestModel.fromJson(Map<String, dynamic> json) => _$PestModelFromJson(json);
  Map<String, dynamic> toJson() => _$PestModelToJson(this);

  static DateTime? _timestampFromJson(dynamic timestamp) {
    if (timestamp is Timestamp) return timestamp.toDate();
    if (timestamp is String) return DateTime.parse(timestamp);
    return null;
  }

  static dynamic _timestampToJson(DateTime? date) {
    if (date == null) return null;
    return date.toIso8601String();
  }
}
