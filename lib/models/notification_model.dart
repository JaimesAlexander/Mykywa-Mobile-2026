import 'package:json_annotation/json_annotation.dart';

part 'notification_model.g.dart';

enum NotificationType {
  @JsonValue('system')
  system,
  @JsonValue('booking')
  booking,
  @JsonValue('message')
  message,
  @JsonValue('alert')
  alert,
}

@JsonSerializable()
class NotificationModel {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  final DateTime timestamp;
  
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.isRead,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) => _$NotificationModelFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationModelToJson(this);

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }

  // Handle Firestore Timestamp <-> DateTime conversions
  static DateTime _dateTimeFromTimestamp(dynamic timestamp) {
    if (timestamp == null) return DateTime.now();
    if (timestamp is DateTime) return timestamp;
    // Assume it's a Firestore Timestamp if we had the actual class, but we use dynamic to avoid direct web/mobile drift
    try {
      return (timestamp as dynamic).toDate();
    } catch (e) {
      if (timestamp is int) return DateTime.fromMillisecondsSinceEpoch(timestamp);
      if (timestamp is String) return DateTime.parse(timestamp);
      return DateTime.now();
    }
  }

  static dynamic _dateTimeToTimestamp(DateTime dateTime) {
    return dateTime.millisecondsSinceEpoch; // Store as int for mock simplicity right now
  }
}
