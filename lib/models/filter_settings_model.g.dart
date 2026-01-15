// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FilterSettingsAdapter extends TypeAdapter<FilterSettings> {
  @override
  final int typeId = 19;

  @override
  FilterSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FilterSettings(
      filterLevel: fields[0] as FilterLevel,
      enableAutoFilter: fields[1] as bool,
      enableAutoReport: fields[2] as bool,
      enableAutoBlock: fields[3] as bool,
      confidenceThreshold: fields[4] as double,
      enabledContentTypes: (fields[5] as List).cast<String>(),
      categoryWeights: (fields[6] as Map).cast<String, double>(),
      enableLearning: fields[7] as bool,
      learningFrequency: fields[8] as int,
      enablePreview: fields[9] as bool,
      advancedSettings: (fields[10] as Map).cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, FilterSettings obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.filterLevel)
      ..writeByte(1)
      ..write(obj.enableAutoFilter)
      ..writeByte(2)
      ..write(obj.enableAutoReport)
      ..writeByte(3)
      ..write(obj.enableAutoBlock)
      ..writeByte(4)
      ..write(obj.confidenceThreshold)
      ..writeByte(5)
      ..write(obj.enabledContentTypes)
      ..writeByte(6)
      ..write(obj.categoryWeights)
      ..writeByte(7)
      ..write(obj.enableLearning)
      ..writeByte(8)
      ..write(obj.learningFrequency)
      ..writeByte(9)
      ..write(obj.enablePreview)
      ..writeByte(10)
      ..write(obj.advancedSettings);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FilterSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FilterSettings _$FilterSettingsFromJson(Map<String, dynamic> json) =>
    FilterSettings(
      filterLevel:
          $enumDecodeNullable(_$FilterLevelEnumMap, json['filterLevel']) ??
              FilterLevel.balanced,
      enableAutoFilter: json['enableAutoFilter'] as bool? ?? true,
      enableAutoReport: json['enableAutoReport'] as bool? ?? false,
      enableAutoBlock: json['enableAutoBlock'] as bool? ?? false,
      confidenceThreshold:
          (json['confidenceThreshold'] as num?)?.toDouble() ?? 0.7,
      enabledContentTypes: (json['enabledContentTypes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const ['article', 'comment'],
      categoryWeights: (json['categoryWeights'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toDouble()),
          ) ??
          const {},
      enableLearning: json['enableLearning'] as bool? ?? true,
      learningFrequency: (json['learningFrequency'] as num?)?.toInt() ?? 7,
      enablePreview: json['enablePreview'] as bool? ?? false,
      advancedSettings:
          json['advancedSettings'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$FilterSettingsToJson(FilterSettings instance) =>
    <String, dynamic>{
      'filterLevel': _$FilterLevelEnumMap[instance.filterLevel]!,
      'enableAutoFilter': instance.enableAutoFilter,
      'enableAutoReport': instance.enableAutoReport,
      'enableAutoBlock': instance.enableAutoBlock,
      'confidenceThreshold': instance.confidenceThreshold,
      'enabledContentTypes': instance.enabledContentTypes,
      'categoryWeights': instance.categoryWeights,
      'enableLearning': instance.enableLearning,
      'learningFrequency': instance.learningFrequency,
      'enablePreview': instance.enablePreview,
      'advancedSettings': instance.advancedSettings,
    };

const _$FilterLevelEnumMap = {
  FilterLevel.strict: 'strict',
  FilterLevel.balanced: 'balanced',
  FilterLevel.relaxed: 'relaxed',
  FilterLevel.custom: 'custom',
};
