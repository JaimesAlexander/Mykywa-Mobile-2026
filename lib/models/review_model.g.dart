// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewModel _$ReviewModelFromJson(Map<String, dynamic> json) => ReviewModel(
  id: json['id'] as String,
  targetId: json['targetId'] as String,
  authorId: json['authorId'] as String,
  rating: (json['rating'] as num).toInt(),
  comment: json['comment'] as String?,
  createdAt: ReviewModel._timestampFromJson(json['createdAt']),
);

Map<String, dynamic> _$ReviewModelToJson(ReviewModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'targetId': instance.targetId,
      'authorId': instance.authorId,
      'rating': instance.rating,
      'comment': instance.comment,
      'createdAt': ReviewModel._timestampToJson(instance.createdAt),
    };
