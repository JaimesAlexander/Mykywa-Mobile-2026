// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crop_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CropModel _$CropModelFromJson(Map<String, dynamic> json) => CropModel(
  id: json['id'] as String,
  name: json['name'] as String,
  scientificName: json['scientificName'] as String? ?? '',
  commonNames:
      (json['commonNames'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  imageUrl: json['imageUrl'] as String,
  category: json['category'] as String? ?? '',
  family: json['family'] as String? ?? '',
  classification: json['classification'] as String? ?? '',
  description: json['description'] as String? ?? '',
  morphology: json['morphology'] as String? ?? '',
  roots: json['roots'] as String? ?? '',
  stem: json['stem'] as String? ?? '',
  leaves: json['leaves'] as String? ?? '',
  flowers: json['flowers'] as String? ?? '',
  fruits: json['fruits'] as String? ?? '',
  fertilization: json['fertilization'] as String? ?? '',
  propagation: json['propagation'] as String? ?? '',
  watering: json['watering'] as String? ?? '',
  irrigationSystems: json['irrigationSystems'] as String? ?? '',
  soil: json['soil'] as String? ?? '',
  monitoring: json['monitoring'] as String? ?? '',
  greenhouses: json['greenhouses'] as String? ?? '',
  machinery: json['machinery'] as String? ?? '',
  certifications: json['certifications'] as String? ?? '',
  heroImageUrl: json['heroImageUrl'] as String?,
  followers: (json['followers'] as num?)?.toInt() ?? 0,
  likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
  createdAt: CropModel._timestampFromJson(json['createdAt']),
  createdBy: json['createdBy'] as String?,
);

Map<String, dynamic> _$CropModelToJson(CropModel instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'scientificName': instance.scientificName,
  'commonNames': instance.commonNames,
  'imageUrl': instance.imageUrl,
  'category': instance.category,
  'family': instance.family,
  'classification': instance.classification,
  'description': instance.description,
  'morphology': instance.morphology,
  'roots': instance.roots,
  'stem': instance.stem,
  'leaves': instance.leaves,
  'flowers': instance.flowers,
  'fruits': instance.fruits,
  'fertilization': instance.fertilization,
  'propagation': instance.propagation,
  'watering': instance.watering,
  'irrigationSystems': instance.irrigationSystems,
  'soil': instance.soil,
  'monitoring': instance.monitoring,
  'greenhouses': instance.greenhouses,
  'machinery': instance.machinery,
  'certifications': instance.certifications,
  'heroImageUrl': instance.heroImageUrl,
  'followers': instance.followers,
  'likesCount': instance.likesCount,
  'createdAt': CropModel._timestampToJson(instance.createdAt),
  'createdBy': instance.createdBy,
};
