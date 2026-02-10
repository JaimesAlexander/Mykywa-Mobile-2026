// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consultation_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConsultationModel _$ConsultationModelFromJson(Map<String, dynamic> json) =>
    ConsultationModel(
      id: json['id'] as String,
      expertId: json['expertId'] as String,
      farmerId: json['farmerId'] as String,
      status:
          $enumDecodeNullable(_$ConsultationStatusEnumMap, json['status']) ??
          ConsultationStatus.pending,
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
      notes: json['notes'] as String?,
      scheduledAt: ConsultationModel._timestampFromJson(json['scheduledAt']),
      createdAt: ConsultationModel._timestampFromJson(json['createdAt']),
    );

Map<String, dynamic> _$ConsultationModelToJson(ConsultationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'expertId': instance.expertId,
      'farmerId': instance.farmerId,
      'status': _$ConsultationStatusEnumMap[instance.status]!,
      'durationMinutes': instance.durationMinutes,
      'price': instance.price,
      'notes': instance.notes,
      'scheduledAt': ConsultationModel._timestampToJson(instance.scheduledAt),
      'createdAt': ConsultationModel._timestampToJson(instance.createdAt),
    };

const _$ConsultationStatusEnumMap = {
  ConsultationStatus.pending: 'pending',
  ConsultationStatus.confirmed: 'confirmed',
  ConsultationStatus.inProgress: 'inProgress',
  ConsultationStatus.completed: 'completed',
  ConsultationStatus.cancelled: 'cancelled',
};
