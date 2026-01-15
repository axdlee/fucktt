// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 18;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings(
      language: fields[0] as String,
      themeMode: fields[1] as String,
      primaryColor: fields[2] as String,
      enableNotifications: fields[3] as bool,
      enableFloatingButton: fields[4] as bool,
      enableAutoStart: fields[5] as bool,
      enableHapticFeedback: fields[6] as bool,
      floatingButtonOpacity: fields[7] as double,
      floatingButtonPosition: fields[8] as FloatingButtonPosition,
      customSettings: (fields[9] as Map).cast<String, dynamic>(),
      isFloatingWindowActive: fields[10] as bool,
      isContentCaptureActive: fields[11] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.language)
      ..writeByte(1)
      ..write(obj.themeMode)
      ..writeByte(2)
      ..write(obj.primaryColor)
      ..writeByte(3)
      ..write(obj.enableNotifications)
      ..writeByte(4)
      ..write(obj.enableFloatingButton)
      ..writeByte(5)
      ..write(obj.enableAutoStart)
      ..writeByte(6)
      ..write(obj.enableHapticFeedback)
      ..writeByte(7)
      ..write(obj.floatingButtonOpacity)
      ..writeByte(8)
      ..write(obj.floatingButtonPosition)
      ..writeByte(9)
      ..write(obj.customSettings)
      ..writeByte(10)
      ..write(obj.isFloatingWindowActive)
      ..writeByte(11)
      ..write(obj.isContentCaptureActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppSettings _$AppSettingsFromJson(Map<String, dynamic> json) => AppSettings(
      language: json['language'] as String? ?? 'zh_CN',
      themeMode: json['themeMode'] as String? ?? 'system',
      primaryColor: json['primaryColor'] as String? ?? '#1890FF',
      enableNotifications: json['enableNotifications'] as bool? ?? true,
      enableFloatingButton: json['enableFloatingButton'] as bool? ?? true,
      enableAutoStart: json['enableAutoStart'] as bool? ?? false,
      enableHapticFeedback: json['enableHapticFeedback'] as bool? ?? true,
      floatingButtonOpacity:
          (json['floatingButtonOpacity'] as num?)?.toDouble() ?? 0.8,
      floatingButtonPosition: $enumDecodeNullable(
              _$FloatingButtonPositionEnumMap,
              json['floatingButtonPosition']) ??
          FloatingButtonPosition.bottomRight,
      customSettings:
          json['customSettings'] as Map<String, dynamic>? ?? const {},
      isFloatingWindowActive: json['isFloatingWindowActive'] as bool? ?? false,
      isContentCaptureActive: json['isContentCaptureActive'] as bool? ?? false,
    );

Map<String, dynamic> _$AppSettingsToJson(AppSettings instance) =>
    <String, dynamic>{
      'language': instance.language,
      'themeMode': instance.themeMode,
      'primaryColor': instance.primaryColor,
      'enableNotifications': instance.enableNotifications,
      'enableFloatingButton': instance.enableFloatingButton,
      'enableAutoStart': instance.enableAutoStart,
      'enableHapticFeedback': instance.enableHapticFeedback,
      'floatingButtonOpacity': instance.floatingButtonOpacity,
      'floatingButtonPosition':
          _$FloatingButtonPositionEnumMap[instance.floatingButtonPosition]!,
      'customSettings': instance.customSettings,
      'isFloatingWindowActive': instance.isFloatingWindowActive,
      'isContentCaptureActive': instance.isContentCaptureActive,
    };

const _$FloatingButtonPositionEnumMap = {
  FloatingButtonPosition.topLeft: 'topLeft',
  FloatingButtonPosition.topRight: 'topRight',
  FloatingButtonPosition.bottomLeft: 'bottomLeft',
  FloatingButtonPosition.bottomRight: 'bottomRight',
  FloatingButtonPosition.centerLeft: 'centerLeft',
  FloatingButtonPosition.centerRight: 'centerRight',
};
