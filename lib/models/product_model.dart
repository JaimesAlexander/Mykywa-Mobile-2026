import 'package:json_annotation/json_annotation.dart';

part 'product_model.g.dart';

enum ProductType {
  product,
  service,
}

@JsonSerializable()
class ProductModel {
  final String id;
  final String sellerId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final ProductType type; // 'product' or 'service'
  final String? cropId;
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.sellerId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.type = ProductType.product,
    this.cropId,
    required this.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => _$ProductModelFromJson(json);
  Map<String, dynamic> toJson() => _$ProductModelToJson(this);
}
