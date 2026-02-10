import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'transaction_model.g.dart';

enum TransactionType { credit, debit }

@JsonSerializable()
class TransactionModel {
  final String id;
  final String userId;
  final double amount;
  final TransactionType type;
  final String? referenceId; // Consultation ID, Product ID, etc.
  final String description;
  
  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.type,
    this.referenceId,
    required this.description,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) => _$TransactionModelFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionModelToJson(this);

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
