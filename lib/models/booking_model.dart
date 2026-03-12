import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'booking_model.g.dart';

enum BookingStatus { pending, confirmed, cancelled }

@JsonSerializable()
class BookingModel {
  final String id;
  final String userId;
  final String scheduleId;
  final BookingStatus status;

  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime bookingTime;

  BookingModel({
    required this.id,
    required this.userId,
    required this.scheduleId,
    this.status = BookingStatus.pending,
    required this.bookingTime,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) =>
      _$BookingModelFromJson(json);
  Map<String, dynamic> toJson() => _$BookingModelToJson(this);

  static DateTime _timestampFromJson(dynamic ts) {
    if (ts is Timestamp) return ts.toDate();
    if (ts is String) return DateTime.parse(ts);
    return DateTime.now();
  }

  static dynamic _timestampToJson(DateTime d) => Timestamp.fromDate(d);
}
