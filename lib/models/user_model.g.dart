// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  uid: json['uid'] as String,
  email: json['email'] as String,
  displayName: json['displayName'] as String,
  photoURL: json['photoURL'] as String?,
  role: $enumDecodeNullable(_$UserRoleEnumMap, json['role']) ?? UserRole.farmer,
  walletBalance: (json['walletBalance'] as num?)?.toDouble() ?? 0.0,
  createdAt: UserModel._timestampFromJson(json['createdAt']),
  lastLogin: UserModel._timestampFromJson(json['lastLogin']),
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'uid': instance.uid,
  'email': instance.email,
  'displayName': instance.displayName,
  'photoURL': instance.photoURL,
  'role': _$UserRoleEnumMap[instance.role]!,
  'walletBalance': instance.walletBalance,
  'createdAt': UserModel._timestampToJson(instance.createdAt),
  'lastLogin': UserModel._timestampToJson(instance.lastLogin),
};

const _$UserRoleEnumMap = {
  UserRole.farmer: 'farmer',
  UserRole.expert: 'expert',
  UserRole.admin: 'admin',
};
