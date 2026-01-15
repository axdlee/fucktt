// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_analysis_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ContentAnalysisResultAdapter extends TypeAdapter<ContentAnalysisResult> {
  @override
  final int typeId = 12;

  @override
  ContentAnalysisResult read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ContentAnalysisResult(
      id: fields[0] as String,
      contentId: fields[1] as String,
      content: fields[2] as String,
      contentType: fields[3] as ContentType,
      valueScores: (fields[4] as Map).cast<String, double>(),
      overallScore: fields[5] as double,
      sentiment: fields[6] as SentimentAnalysis,
      extractedTopics: (fields[7] as List).cast<String>(),
      matchedKeywords: (fields[8] as List).cast<String>(),
      recommendedAction: fields[9] as FilterAction,
      analyzedAt: fields[10] as DateTime,
      aiProviderId: fields[11] as String,
      promptTemplateId: fields[12] as String,
      rawResponse: (fields[13] as Map).cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, ContentAnalysisResult obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.contentId)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.contentType)
      ..writeByte(4)
      ..write(obj.valueScores)
      ..writeByte(5)
      ..write(obj.overallScore)
      ..writeByte(6)
      ..write(obj.sentiment)
      ..writeByte(7)
      ..write(obj.extractedTopics)
      ..writeByte(8)
      ..write(obj.matchedKeywords)
      ..writeByte(9)
      ..write(obj.recommendedAction)
      ..writeByte(10)
      ..write(obj.analyzedAt)
      ..writeByte(11)
      ..write(obj.aiProviderId)
      ..writeByte(12)
      ..write(obj.promptTemplateId)
      ..writeByte(13)
      ..write(obj.rawResponse);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentAnalysisResultAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SentimentAnalysisAdapter extends TypeAdapter<SentimentAnalysis> {
  @override
  final int typeId = 13;

  @override
  SentimentAnalysis read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SentimentAnalysis(
      positive: fields[0] as double,
      negative: fields[1] as double,
      neutral: fields[2] as double,
      dominantSentiment: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SentimentAnalysis obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.positive)
      ..writeByte(1)
      ..write(obj.negative)
      ..writeByte(2)
      ..write(obj.neutral)
      ..writeByte(3)
      ..write(obj.dominantSentiment);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SentimentAnalysisAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContentAnalysisResult _$ContentAnalysisResultFromJson(
        Map<String, dynamic> json) =>
    ContentAnalysisResult(
      id: json['id'] as String,
      contentId: json['contentId'] as String,
      content: json['content'] as String,
      contentType: $enumDecode(_$ContentTypeEnumMap, json['contentType']),
      valueScores: (json['valueScores'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toDouble()),
          ) ??
          const {},
      overallScore: (json['overallScore'] as num).toDouble(),
      sentiment:
          SentimentAnalysis.fromJson(json['sentiment'] as Map<String, dynamic>),
      extractedTopics: (json['extractedTopics'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      matchedKeywords: (json['matchedKeywords'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      recommendedAction:
          $enumDecode(_$FilterActionEnumMap, json['recommendedAction']),
      analyzedAt: DateTime.parse(json['analyzedAt'] as String),
      aiProviderId: json['aiProviderId'] as String,
      promptTemplateId: json['promptTemplateId'] as String,
      rawResponse: json['rawResponse'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$ContentAnalysisResultToJson(
        ContentAnalysisResult instance) =>
    <String, dynamic>{
      'id': instance.id,
      'contentId': instance.contentId,
      'content': instance.content,
      'contentType': _$ContentTypeEnumMap[instance.contentType]!,
      'valueScores': instance.valueScores,
      'overallScore': instance.overallScore,
      'sentiment': instance.sentiment,
      'extractedTopics': instance.extractedTopics,
      'matchedKeywords': instance.matchedKeywords,
      'recommendedAction': _$FilterActionEnumMap[instance.recommendedAction]!,
      'analyzedAt': instance.analyzedAt.toIso8601String(),
      'aiProviderId': instance.aiProviderId,
      'promptTemplateId': instance.promptTemplateId,
      'rawResponse': instance.rawResponse,
    };

const _$ContentTypeEnumMap = {
  ContentType.article: 'article',
  ContentType.comment: 'comment',
  ContentType.video: 'video',
  ContentType.image: 'image',
  ContentType.author: 'author',
  ContentType.advertisement: 'advertisement',
};

const _$FilterActionEnumMap = {
  FilterAction.allow: 'allow',
  FilterAction.blur: 'blur',
  FilterAction.warning: 'warning',
  FilterAction.block: 'block',
  FilterAction.askUser: 'askUser',
};

SentimentAnalysis _$SentimentAnalysisFromJson(Map<String, dynamic> json) =>
    SentimentAnalysis(
      positive: (json['positive'] as num).toDouble(),
      negative: (json['negative'] as num).toDouble(),
      neutral: (json['neutral'] as num).toDouble(),
      dominantSentiment: json['dominantSentiment'] as String,
    );

Map<String, dynamic> _$SentimentAnalysisToJson(SentimentAnalysis instance) =>
    <String, dynamic>{
      'positive': instance.positive,
      'negative': instance.negative,
      'neutral': instance.neutral,
      'dominantSentiment': instance.dominantSentiment,
    };
