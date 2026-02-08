// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pest_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PestModel _$PestModelFromJson(Map<String, dynamic> json) => PestModel(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  imageUrl: json['imageUrl'] as String,
  associatedCropId: json['associatedCropId'] as String?,
  cloneFromId: json['cloneFromId'] as String?,
);

Map<String, dynamic> _$PestModelToJson(PestModel instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'imageUrl': instance.imageUrl,
  'associatedCropId': instance.associatedCropId,
  'cloneFromId': instance.cloneFromId,
};
