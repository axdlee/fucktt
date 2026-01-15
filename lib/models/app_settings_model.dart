// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'enums/user_config_enums.dart';

part 'app_settings_model.g.dart';

@HiveType(typeId: 18)
@JsonSerializable()
class AppSettings {
  @HiveField(0)
  final String language; // 语言设置

  @HiveField(1)
  final String themeMode; // 主题模式

  @HiveField(2)
  final String primaryColor; // 主色调

  @HiveField(3)
  final bool enableNotifications; // 开启通知

  @HiveField(4)
  final bool enableFloatingButton; // 开启悬浮按钮

  @HiveField(5)
  final bool enableAutoStart; // 开机自启

  @HiveField(6)
  final bool enableHapticFeedback; // 触觉反馈

  @HiveField(7)
  final double floatingButtonOpacity; // 悬浮按钮透明度

  @HiveField(8)
  final FloatingButtonPosition floatingButtonPosition; // 悬浮按钮位置

  @HiveField(9)
  final Map<String, dynamic> customSettings; // 自定义设置

  @HiveField(10)
  final bool isFloatingWindowActive; // 悬浮窗是否激活

  @HiveField(11)
  final bool isContentCaptureActive; // 内容捕获是否激活

  AppSettings({
    this.language = 'zh_CN',
    this.themeMode = 'system',
    this.primaryColor = '#1890FF',
    this.enableNotifications = true,
    this.enableFloatingButton = true,
    this.enableAutoStart = false,
    this.enableHapticFeedback = true,
    this.floatingButtonOpacity = 0.8,
    this.floatingButtonPosition = FloatingButtonPosition.bottomRight,
    this.customSettings = const {},
    this.isFloatingWindowActive = false,
    this.isContentCaptureActive = false,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$AppSettingsToJson(this);

  AppSettings copyWith({
    String? language,
    String? themeMode,
    String? primaryColor,
    bool? enableNotifications,
    bool? enableFloatingButton,
    bool? enableAutoStart,
    bool? enableHapticFeedback,
    double? floatingButtonOpacity,
    FloatingButtonPosition? floatingButtonPosition,
    Map<String, dynamic>? customSettings,
    bool? isFloatingWindowActive,
    bool? isContentCaptureActive,
  }) {
    return AppSettings(
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      primaryColor: primaryColor ?? this.primaryColor,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      enableFloatingButton: enableFloatingButton ?? this.enableFloatingButton,
      enableAutoStart: enableAutoStart ?? this.enableAutoStart,
      enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
      floatingButtonOpacity:
          floatingButtonOpacity ?? this.floatingButtonOpacity,
      floatingButtonPosition:
          floatingButtonPosition ?? this.floatingButtonPosition,
      customSettings: customSettings ?? this.customSettings,
      isFloatingWindowActive:
          isFloatingWindowActive ?? this.isFloatingWindowActive,
      isContentCaptureActive:
          isContentCaptureActive ?? this.isContentCaptureActive,
    );
  }
}
