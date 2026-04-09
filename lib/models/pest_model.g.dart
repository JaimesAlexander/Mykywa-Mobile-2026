// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pest_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PestModel _$PestModelFromJson(Map<String, dynamic> json) => PestModel(
  id: json['id'] as String,
  name: json['name'] as String,
  scientificName: json['scientificName'] as String? ?? '',
  description: json['description'] as String,
  imageUrl: json['imageUrl'] as String,
  associatedCropId: json['associatedCropId'] as String?,
  cloneFromId: json['cloneFromId'] as String?,
  symptoms: json['symptoms'] as String? ?? '',
  treatment: json['treatment'] as String? ?? '',
  prevention: json['prevention'] as String? ?? '',
  createdAt: PestModel._timestampFromJson(json['createdAt']),
  createdBy: json['createdBy'] as String?,
);

Map<String, dynamic> _$PestModelToJson(PestModel instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'scientificName': instance.scientificName,
  'description': instance.description,
  'imageUrl': instance.imageUrl,
  'associatedCropId': instance.associatedCropId,
  'cloneFromId': instance.cloneFromId,
  'symptoms': instance.symptoms,
  'treatment': instance.treatment,
  'prevention': instance.prevention,
  'createdAt': PestModel._timestampToJson(instance.createdAt),
  'createdBy': instance.createdBy,
};
