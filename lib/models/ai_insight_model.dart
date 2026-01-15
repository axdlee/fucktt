// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ai_insight_model.g.dart';

/// AI洞察模型
@HiveType(typeId: 15)
@JsonSerializable()
class AIInsightModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String analysisType; // 分析类型

  @HiveField(3)
  final String prompt; // 使用的Prompt

  @HiveField(4)
  final String aiResponse; // AI响应

  @HiveField(5)
  final String aiProviderId;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final Map<String, dynamic> inputData; // 输入数据

  @HiveField(8)
  final Map<String, dynamic> extractedInsights; // 提取的洞察

  AIInsightModel({
    required this.id,
    required this.userId,
    required this.analysisType,
    required this.prompt,
    required this.aiResponse,
    required this.aiProviderId,
    required this.createdAt,
    this.inputData = const {},
    this.extractedInsights = const {},
  });

  factory AIInsightModel.fromJson(Map<String, dynamic> json) =>
      _$AIInsightModelFromJson(json);

  Map<String, dynamic> toJson() => _$AIInsightModelToJson(this);
}
