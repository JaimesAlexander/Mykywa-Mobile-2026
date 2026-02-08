// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScheduleModel _$ScheduleModelFromJson(Map<String, dynamic> json) =>
    ScheduleModel(
      id: json['id'] as String,
      title: json['title'] as String,
      startTime: ScheduleModel._timestampFromJson(json['startTime']),
      instructorId: json['instructorId'] as String,
      capacity: (json['capacity'] as num).toInt(),
      currentBookings: (json['currentBookings'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ScheduleModelToJson(ScheduleModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'startTime': ScheduleModel._timestampToJson(instance.startTime),
      'instructorId': instance.instructorId,
      'capacity': instance.capacity,
      'currentBookings': instance.currentBookings,
    };
