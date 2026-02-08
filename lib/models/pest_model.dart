import 'package:json_annotation/json_annotation.dart';

part 'pest_model.g.dart';

@JsonSerializable()
class PestModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String? associatedCropId;
  final String? cloneFromId; // ID of the original pest if this is a clone

  PestModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    this.associatedCropId,
    this.cloneFromId,
  });

  factory PestModel.fromJson(Map<String, dynamic> json) => _$PestModelFromJson(json);
  Map<String, dynamic> toJson() => _$PestModelToJson(this);
}
