import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'consultation_model.g.dart';

enum ConsultationStatus { pending, confirmed, inProgress, completed, cancelled }

@JsonSerializable()
class ConsultationModel {
  final String id;
  final String expertId;
  final String farmerId;
  final ConsultationStatus status;
  final int durationMinutes; // 15, 30, 60
  final double price;
  final String? notes;
  
  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime scheduledAt;
  
  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime createdAt;

  ConsultationModel({
    required this.id,
    required this.expertId,
    required this.farmerId,
    this.status = ConsultationStatus.pending,
    required this.durationMinutes,
    required this.price,
    this.notes,
    required this.scheduledAt,
    required this.createdAt,
  });

  factory ConsultationModel.fromJson(Map<String, dynamic> json) => _$ConsultationModelFromJson(json);
  Map<String, dynamic> toJson() => _$ConsultationModelToJson(this);

  static DateTime _timestampFromJson(dynamic ts) {
    if (ts is Timestamp) {
      return ts.toDate();
    } else if (ts is String) {
      return DateTime.parse(ts);
    }
    return DateTime.now();
  }
  static dynamic _timestampToJson(DateTime? d) => d == null ? null : Timestamp.fromDate(d);
}
