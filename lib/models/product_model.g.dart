// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductModel _$ProductModelFromJson(Map<String, dynamic> json) => ProductModel(
  id: json['id'] as String,
  sellerId: json['sellerId'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  price: (json['price'] as num).toDouble(),
  imageUrl: json['imageUrl'] as String,
  type:
      $enumDecodeNullable(_$ProductTypeEnumMap, json['type']) ??
      ProductType.product,
  cropId: json['cropId'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ProductModelToJson(ProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sellerId': instance.sellerId,
      'name': instance.name,
      'description': instance.description,
      'price': instance.price,
      'imageUrl': instance.imageUrl,
      'type': _$ProductTypeEnumMap[instance.type]!,
      'cropId': instance.cropId,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$ProductTypeEnumMap = {
  ProductType.product: 'product',
  ProductType.service: 'service',
};
