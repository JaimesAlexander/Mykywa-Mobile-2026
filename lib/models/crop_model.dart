import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'crop_model.g.dart';

@JsonSerializable()
class CropModel {
  final String id;
  final String name;
  final String scientificName;
  final List<String> commonNames;
  final String imageUrl;
  final String category; // Frutales, Hortalizas, Cereales, Leguminosas, etc.
  final String family;
  final String classification; // Clasificación provisional

  // Descripción sections
  final String description;
  final String morphology;
  final String roots;
  final String stem;
  final String leaves;
  final String flowers;
  final String fruits;

  // Cultivation info sections
  final String fertilization;
  final String propagation;
  final String watering;
  final String irrigationSystems;
  final String soil;
  final String monitoring;
  final String greenhouses;
  final String machinery;
  final String certifications;

  // Hub stats
  final String? heroImageUrl;
  final int followers;
  final int likesCount;

  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime? createdAt;

  final String? createdBy; // uid of the expert who added it

  CropModel({
    required this.id,
    required this.name,
    this.scientificName = '',
    this.commonNames = const [],
    required this.imageUrl,
    this.category = '',
    this.family = '',
    this.classification = '',
    this.description = '',
    this.morphology = '',
    this.roots = '',
    this.stem = '',
    this.leaves = '',
    this.flowers = '',
    this.fruits = '',
    this.fertilization = '',
    this.propagation = '',
    this.watering = '',
    this.irrigationSystems = '',
    this.soil = '',
    this.monitoring = '',
    this.greenhouses = '',
    this.machinery = '',
    this.certifications = '',
    this.heroImageUrl,
    this.followers = 0,
    this.likesCount = 0,
    this.createdAt,
    this.createdBy,
  });

  factory CropModel.fromJson(Map<String, dynamic> json) => _$CropModelFromJson(json);
  Map<String, dynamic> toJson() => _$CropModelToJson(this);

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
