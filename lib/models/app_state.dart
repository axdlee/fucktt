// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import '../services/content_capture_service.dart';
import 'user_config_model.dart';
import 'app_settings_model.dart';
import 'filter_settings_model.dart';
import 'privacy_settings_model.dart';

/// 应用状态模型
///
/// 封装AppProvider的所有状态数据
class AppState {
  final UserConfigModel? userConfig;
  final ThemeMode themeMode;
  final Color primaryColor;
  final bool isInitialized;
  final bool isFloatingWindowActive;
  final bool isContentCaptureActive;
  final List<CapturedContent> capturedContents;

  const AppState({
    this.userConfig,
    this.themeMode = ThemeMode.system,
    this.primaryColor = const Color(0xFF2196F3),
    this.isInitialized = false,
    this.isFloatingWindowActive = false,
    this.isContentCaptureActive = false,
    this.capturedContents = const [],
  });

  /// 获取应用设置
  AppSettings get appSettings => userConfig?.appSettings ?? AppSettings();

  /// 获取过滤设置
  FilterSettings get filterSettings =>
      userConfig?.filterSettings ?? FilterSettings();

  /// 获取隐私设置
  PrivacySettings get privacySettings =>
      userConfig?.privacySettings ?? PrivacySettings();

  /// 复制并更新部分状态
  AppState copyWith({
    UserConfigModel? userConfig,
    ThemeMode? themeMode,
    Color? primaryColor,
    bool? isInitialized,
    bool? isFloatingWindowActive,
    bool? isContentCaptureActive,
    List<CapturedContent>? capturedContents,
  }) {
    return AppState(
      userConfig: userConfig ?? this.userConfig,
      themeMode: themeMode ?? this.themeMode,
      primaryColor: primaryColor ?? this.primaryColor,
      isInitialized: isInitialized ?? this.isInitialized,
      isFloatingWindowActive:
          isFloatingWindowActive ?? this.isFloatingWindowActive,
      isContentCaptureActive:
          isContentCaptureActive ?? this.isContentCaptureActive,
      capturedContents: capturedContents ?? this.capturedContents,
    );
  }

  @override
  String toString() {
    return 'AppState('
        'userConfig: $userConfig, '
        'themeMode: $themeMode, '
        'isInitialized: $isInitialized, '
        'isFloatingWindowActive: $isFloatingWindowActive, '
        'isContentCaptureActive: $isContentCaptureActive, '
        'capturedContents: ${capturedContents.length})';
  }
}
