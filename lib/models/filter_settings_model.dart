// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'enums/user_config_enums.dart';

part 'filter_settings_model.g.dart';

@HiveType(typeId: 19)
@JsonSerializable()
class FilterSettings {
  @HiveField(0)
  final FilterLevel filterLevel; // 过滤级别

  @HiveField(1)
  final bool enableAutoFilter; // 自动过滤

  @HiveField(2)
  final bool enableAutoReport; // 自动举报

  @HiveField(3)
  final bool enableAutoBlock; // 自动拉黑

  @HiveField(4)
  final double confidenceThreshold; // 置信度阈值

  @HiveField(5)
  final List<String> enabledContentTypes; // 启用的内容类型

  @HiveField(6)
  final Map<String, double> categoryWeights; // 分类权重

  @HiveField(7)
  final bool enableLearning; // 开启学习功能

  @HiveField(8)
  final int learningFrequency; // 学习频率（天）

  @HiveField(9)
  final bool enablePreview; // 开启预览模式

  @HiveField(10)
  final Map<String, dynamic> advancedSettings; // 高级设置

  FilterSettings({
    this.filterLevel = FilterLevel.balanced,
    this.enableAutoFilter = true,
    this.enableAutoReport = false,
    this.enableAutoBlock = false,
    this.confidenceThreshold = 0.7,
    this.enabledContentTypes = const ['article', 'comment'],
    this.categoryWeights = const {},
    this.enableLearning = true,
    this.learningFrequency = 7,
    this.enablePreview = false,
    this.advancedSettings = const {},
  });

  factory FilterSettings.fromJson(Map<String, dynamic> json) =>
      _$FilterSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$FilterSettingsToJson(this);

  FilterSettings copyWith({
    FilterLevel? filterLevel,
    bool? enableAutoFilter,
    bool? enableAutoReport,
    bool? enableAutoBlock,
    double? confidenceThreshold,
    List<String>? enabledContentTypes,
    Map<String, double>? categoryWeights,
    bool? enableLearning,
    int? learningFrequency,
    bool? enablePreview,
    Map<String, dynamic>? advancedSettings,
  }) {
    return FilterSettings(
      filterLevel: filterLevel ?? this.filterLevel,
      enableAutoFilter: enableAutoFilter ?? this.enableAutoFilter,
      enableAutoReport: enableAutoReport ?? this.enableAutoReport,
      enableAutoBlock: enableAutoBlock ?? this.enableAutoBlock,
      confidenceThreshold: confidenceThreshold ?? this.confidenceThreshold,
      enabledContentTypes: enabledContentTypes ?? this.enabledContentTypes,
      categoryWeights: categoryWeights ?? this.categoryWeights,
      enableLearning: enableLearning ?? this.enableLearning,
      learningFrequency: learningFrequency ?? this.learningFrequency,
      enablePreview: enablePreview ?? this.enablePreview,
      advancedSettings: advancedSettings ?? this.advancedSettings,
    );
  }
}
