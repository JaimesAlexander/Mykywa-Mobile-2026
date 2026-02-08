import 'package:json_annotation/json_annotation.dart';

part 'crop_model.g.dart';

@JsonSerializable()
class CropModel {
  final String id;
  final String name;
  final String imageUrl;
  final String description;

  CropModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.description = '',
  });

  factory CropModel.fromJson(Map<String, dynamic> json) => _$CropModelFromJson(json);
  Map<String, dynamic> toJson() => _$CropModelToJson(this);
}
