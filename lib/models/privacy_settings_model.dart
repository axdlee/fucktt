// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'privacy_settings_model.g.dart';

@HiveType(typeId: 21)
@JsonSerializable()
class PrivacySettings {
  @HiveField(0)
  final bool enableDataCollection; // 数据收集

  @HiveField(1)
  final bool enableAnalytics; // 分析统计

  @HiveField(2)
  final bool enableCrashReporting; // 崩溃报告

  @HiveField(3)
  final bool enableLocalStorage; // 本地存储

  @HiveField(4)
  final int dataRetentionDays; // 数据保留天数

  @HiveField(5)
  final bool enableEncryption; // 开启加密

  @HiveField(6)
  final List<String> sensitiveDataTypes; // 敏感数据类型

  @HiveField(7)
  final Map<String, bool> permissions; // 权限设置

  PrivacySettings({
    this.enableDataCollection = true,
    this.enableAnalytics = false,
    this.enableCrashReporting = true,
    this.enableLocalStorage = true,
    this.dataRetentionDays = 30,
    this.enableEncryption = true,
    this.sensitiveDataTypes = const [],
    this.permissions = const {},
  });

  factory PrivacySettings.fromJson(Map<String, dynamic> json) =>
      _$PrivacySettingsFromJson(json);

  Map<String, dynamic> toJson() => _$PrivacySettingsToJson(this);

  PrivacySettings copyWith({
    bool? enableDataCollection,
    bool? enableAnalytics,
    bool? enableCrashReporting,
    bool? enableLocalStorage,
    int? dataRetentionDays,
    bool? enableEncryption,
    List<String>? sensitiveDataTypes,
    Map<String, bool>? permissions,
  }) {
    return PrivacySettings(
      enableDataCollection: enableDataCollection ?? this.enableDataCollection,
      enableAnalytics: enableAnalytics ?? this.enableAnalytics,
      enableCrashReporting: enableCrashReporting ?? this.enableCrashReporting,
      enableLocalStorage: enableLocalStorage ?? this.enableLocalStorage,
      dataRetentionDays: dataRetentionDays ?? this.dataRetentionDays,
      enableEncryption: enableEncryption ?? this.enableEncryption,
      sensitiveDataTypes: sensitiveDataTypes ?? this.sensitiveDataTypes,
      permissions: permissions ?? this.permissions,
    );
  }
}
