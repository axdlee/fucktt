// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

import 'behavior_types.dart';
import 'behavior_enums.dart';

part 'content_analysis_model.g.dart';

/// 内容分析结果模型
@HiveType(typeId: 12)
@JsonSerializable()
class ContentAnalysisResult {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String contentId;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final ContentType contentType;

  @HiveField(4)
  final Map<String, double> valueScores; // 价值观分数

  @HiveField(5)
  final double overallScore; // 总体匹配分数

  @HiveField(6)
  final SentimentAnalysis sentiment; // 情感分析

  @HiveField(7)
  final List<String> extractedTopics; // 提取的主题

  @HiveField(8)
  final List<String> matchedKeywords; // 匹配的关键词

  @HiveField(9)
  final FilterAction recommendedAction; // 推荐的过滤动作

  @HiveField(10)
  final DateTime analyzedAt;

  @HiveField(11)
  final String aiProviderId; // 使用的AI服务商

  @HiveField(12)
  final String promptTemplateId; // 使用的Prompt模板

  @HiveField(13)
  final Map<String, dynamic> rawResponse; // AI原始响应

  ContentAnalysisResult({
    required this.id,
    required this.contentId,
    required this.content,
    required this.contentType,
    this.valueScores = const {},
    required this.overallScore,
    required this.sentiment,
    this.extractedTopics = const [],
    this.matchedKeywords = const [],
    required this.recommendedAction,
    required this.analyzedAt,
    required this.aiProviderId,
    required this.promptTemplateId,
    this.rawResponse = const {},
  });

  factory ContentAnalysisResult.fromJson(Map<String, dynamic> json) =>
      _$ContentAnalysisResultFromJson(json);

  Map<String, dynamic> toJson() => _$ContentAnalysisResultToJson(this);
}

/// 情感分析模型
@HiveType(typeId: 13)
@JsonSerializable()
class SentimentAnalysis {
  @HiveField(0)
  final double positive; // 正面情感 0.0-1.0

  @HiveField(1)
  final double negative; // 负面情感 0.0-1.0

  @HiveField(2)
  final double neutral; // 中性情感 0.0-1.0

  @HiveField(3)
  final String dominantSentiment; // 主导情感

  const SentimentAnalysis({
    required this.positive,
    required this.negative,
    required this.neutral,
    required this.dominantSentiment,
  });

  factory SentimentAnalysis.fromJson(Map<String, dynamic> json) =>
      _$SentimentAnalysisFromJson(json);

  Map<String, dynamic> toJson() => _$SentimentAnalysisToJson(this);
}
