// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_insight_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AIInsightModelAdapter extends TypeAdapter<AIInsightModel> {
  @override
  final int typeId = 15;

  @override
  AIInsightModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AIInsightModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      analysisType: fields[2] as String,
      prompt: fields[3] as String,
      aiResponse: fields[4] as String,
      aiProviderId: fields[5] as String,
      createdAt: fields[6] as DateTime,
      inputData: (fields[7] as Map).cast<String, dynamic>(),
      extractedInsights: (fields[8] as Map).cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, AIInsightModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.analysisType)
      ..writeByte(3)
      ..write(obj.prompt)
      ..writeByte(4)
      ..write(obj.aiResponse)
      ..writeByte(5)
      ..write(obj.aiProviderId)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.inputData)
      ..writeByte(8)
      ..write(obj.extractedInsights);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AIInsightModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AIInsightModel _$AIInsightModelFromJson(Map<String, dynamic> json) =>
    AIInsightModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      analysisType: json['analysisType'] as String,
      prompt: json['prompt'] as String,
      aiResponse: json['aiResponse'] as String,
      aiProviderId: json['aiProviderId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      inputData: json['inputData'] as Map<String, dynamic>? ?? const {},
      extractedInsights:
          json['extractedInsights'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$AIInsightModelToJson(AIInsightModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'analysisType': instance.analysisType,
      'prompt': instance.prompt,
      'aiResponse': instance.aiResponse,
      'aiProviderId': instance.aiProviderId,
      'createdAt': instance.createdAt.toIso8601String(),
      'inputData': instance.inputData,
      'extractedInsights': instance.extractedInsights,
    };
