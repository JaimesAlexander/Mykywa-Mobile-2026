import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'schedule_model.g.dart';

@JsonSerializable()
class ScheduleModel {
  final String id;
  final String title;
  final String instructorId;
  final int capacity;
  final int currentBookings;

  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime startTime;

  ScheduleModel({
    required this.id,
    required this.title,
    required this.startTime,
    required this.instructorId,
    required this.capacity,
    this.currentBookings = 0,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduleModelFromJson(json);
  Map<String, dynamic> toJson() => _$ScheduleModelToJson(this);

  static DateTime _timestampFromJson(dynamic ts) {
    if (ts is Timestamp) return ts.toDate();
    if (ts is String) return DateTime.parse(ts);
    return DateTime.now();
  }

  static dynamic _timestampToJson(DateTime d) => Timestamp.fromDate(d);
}
