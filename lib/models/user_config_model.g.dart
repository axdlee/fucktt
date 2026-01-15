// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_config_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserConfigModelAdapter extends TypeAdapter<UserConfigModel> {
  @override
  final int typeId = 16;

  @override
  UserConfigModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserConfigModel(
      userId: fields[0] as String,
      userName: fields[1] as String,
      avatar: fields[2] as String?,
      appSettings: fields[3] as AppSettings,
      filterSettings: fields[4] as FilterSettings,
      privacySettings: fields[5] as PrivacySettings,
      createdAt: fields[6] as DateTime,
      updatedAt: fields[7] as DateTime,
      version: fields[8] as String,
    );
  }

  @override
  void write(BinaryWriter writer, UserConfigModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.userId)
      ..writeByte(1)
      ..write(obj.userName)
      ..writeByte(2)
      ..write(obj.avatar)
      ..writeByte(3)
      ..write(obj.appSettings)
      ..writeByte(4)
      ..write(obj.filterSettings)
      ..writeByte(5)
      ..write(obj.privacySettings)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.updatedAt)
      ..writeByte(8)
      ..write(obj.version);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserConfigModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserConfigModel _$UserConfigModelFromJson(Map<String, dynamic> json) =>
    UserConfigModel(
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      avatar: json['avatar'] as String?,
      appSettings:
          AppSettings.fromJson(json['appSettings'] as Map<String, dynamic>),
      filterSettings: FilterSettings.fromJson(
          json['filterSettings'] as Map<String, dynamic>),
      privacySettings: PrivacySettings.fromJson(
          json['privacySettings'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      version: json['version'] as String,
    );

Map<String, dynamic> _$UserConfigModelToJson(UserConfigModel instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'userName': instance.userName,
      'avatar': instance.avatar,
      'appSettings': instance.appSettings,
      'filterSettings': instance.filterSettings,
      'privacySettings': instance.privacySettings,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'version': instance.version,
    };
