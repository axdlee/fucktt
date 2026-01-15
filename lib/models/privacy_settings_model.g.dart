// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PrivacySettingsAdapter extends TypeAdapter<PrivacySettings> {
  @override
  final int typeId = 21;

  @override
  PrivacySettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PrivacySettings(
      enableDataCollection: fields[0] as bool,
      enableAnalytics: fields[1] as bool,
      enableCrashReporting: fields[2] as bool,
      enableLocalStorage: fields[3] as bool,
      dataRetentionDays: fields[4] as int,
      enableEncryption: fields[5] as bool,
      sensitiveDataTypes: (fields[6] as List).cast<String>(),
      permissions: (fields[7] as Map).cast<String, bool>(),
    );
  }

  @override
  void write(BinaryWriter writer, PrivacySettings obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.enableDataCollection)
      ..writeByte(1)
      ..write(obj.enableAnalytics)
      ..writeByte(2)
      ..write(obj.enableCrashReporting)
      ..writeByte(3)
      ..write(obj.enableLocalStorage)
      ..writeByte(4)
      ..write(obj.dataRetentionDays)
      ..writeByte(5)
      ..write(obj.enableEncryption)
      ..writeByte(6)
      ..write(obj.sensitiveDataTypes)
      ..writeByte(7)
      ..write(obj.permissions);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PrivacySettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PrivacySettings _$PrivacySettingsFromJson(Map<String, dynamic> json) =>
    PrivacySettings(
      enableDataCollection: json['enableDataCollection'] as bool? ?? true,
      enableAnalytics: json['enableAnalytics'] as bool? ?? false,
      enableCrashReporting: json['enableCrashReporting'] as bool? ?? true,
      enableLocalStorage: json['enableLocalStorage'] as bool? ?? true,
      dataRetentionDays: (json['dataRetentionDays'] as num?)?.toInt() ?? 30,
      enableEncryption: json['enableEncryption'] as bool? ?? true,
      sensitiveDataTypes: (json['sensitiveDataTypes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      permissions: (json['permissions'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as bool),
          ) ??
          const {},
    );

Map<String, dynamic> _$PrivacySettingsToJson(PrivacySettings instance) =>
    <String, dynamic>{
      'enableDataCollection': instance.enableDataCollection,
      'enableAnalytics': instance.enableAnalytics,
      'enableCrashReporting': instance.enableCrashReporting,
      'enableLocalStorage': instance.enableLocalStorage,
      'dataRetentionDays': instance.dataRetentionDays,
      'enableEncryption': instance.enableEncryption,
      'sensitiveDataTypes': instance.sensitiveDataTypes,
      'permissions': instance.permissions,
    };
