// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PostModel _$PostModelFromJson(Map<String, dynamic> json) => PostModel(
  id: json['id'] as String,
  authorId: json['authorId'] as String,
  content: json['content'] as String,
  imageUrl: json['imageUrl'] as String?,
  videoUrl: json['videoUrl'] as String?,
  audioUrl: json['audioUrl'] as String?,
  pdfUrl: json['pdfUrl'] as String?,
  pdfName: json['pdfName'] as String?,
  topicId: json['topicId'] as String?,
  cropId: json['cropId'] as String?,
  hashtags:
      (json['hashtags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  likes: (json['likes'] as num?)?.toInt() ?? 0,
  commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
  shareCount: (json['shareCount'] as num?)?.toInt() ?? 0,
  sharedPostId: json['sharedPostId'] as String?,
  reactions: PostModel._reactionsFromJson(json['reactions']),
  createdAt: PostModel._timestampFromJson(json['createdAt']),
);

Map<String, dynamic> _$PostModelToJson(PostModel instance) => <String, dynamic>{
  'id': instance.id,
  'authorId': instance.authorId,
  'content': instance.content,
  'imageUrl': instance.imageUrl,
  'videoUrl': instance.videoUrl,
  'audioUrl': instance.audioUrl,
  'pdfUrl': instance.pdfUrl,
  'pdfName': instance.pdfName,
  'topicId': instance.topicId,
  'cropId': instance.cropId,
  'hashtags': instance.hashtags,
  'likes': instance.likes,
  'commentCount': instance.commentCount,
  'shareCount': instance.shareCount,
  'sharedPostId': instance.sharedPostId,
  'reactions': PostModel._reactionsToJson(instance.reactions),
  'createdAt': PostModel._timestampToJson(instance.createdAt),
};
