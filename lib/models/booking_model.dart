import 'package:json_annotation/json_annotation.dart';

part 'booking_model.g.dart';

enum BookingStatus {
  confirmed,
  cancelled,
  waitlisted,
}

@JsonSerializable()
class BookingModel {
  final String id;
  final String userId;
  final String scheduleId;
  final BookingStatus status;
  final DateTime bookingTime;

  BookingModel({
    required this.id,
    required this.userId,
    required this.scheduleId,
    this.status = BookingStatus.confirmed,
    required this.bookingTime,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) => _$BookingModelFromJson(json);
  Map<String, dynamic> toJson() => _$BookingModelToJson(this);
}
