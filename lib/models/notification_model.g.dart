// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationModel _$NotificationModelFromJson(Map<String, dynamic> json) =>
    NotificationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      type: $enumDecode(_$NotificationTypeEnumMap, json['type']),
      timestamp: NotificationModel._dateTimeFromTimestamp(json['timestamp']),
      isRead: json['isRead'] as bool,
    );

Map<String, dynamic> _$NotificationModelToJson(NotificationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'message': instance.message,
      'type': _$NotificationTypeEnumMap[instance.type]!,
      'timestamp': NotificationModel._dateTimeToTimestamp(instance.timestamp),
      'isRead': instance.isRead,
    };

const _$NotificationTypeEnumMap = {
  NotificationType.system: 'system',
  NotificationType.booking: 'booking',
  NotificationType.message: 'message',
  NotificationType.alert: 'alert',
};
