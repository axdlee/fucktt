// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/app_settings_model.dart';
import '../../constants/app_constants.dart';

/// 主题管理器 - 负责主题相关的操作
class ThemeManager {
  /// 应用主题设置到状态
  void applyThemeSettings(
    AppSettings settings,
    void Function(ThemeMode, Color) updateState,
    void Function(ThemeMode) updateSystemUI,
  ) {
    final themeMode = _parseThemeMode(settings.themeMode);
    final primaryColor = _parseColor(settings.primaryColor);
    updateState(themeMode, primaryColor);
    updateSystemUI(themeMode);
  }

  /// 设置主题模式
  AppSettings setThemeMode(AppSettings settings, ThemeMode mode) {
    return settings.copyWith(
      themeMode: mode.toString().split('.').last,
    );
  }

  /// 设置主色调
  AppSettings setPrimaryColor(AppSettings settings, Color color) {
    return settings.copyWith(
      primaryColor:
          '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}',
    );
  }

  /// 更新系统UI覆盖样式
  void updateSystemUIOverlay(ThemeMode themeMode) {
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark);

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: isDark ? Colors.black : Colors.white,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
    );
  }

  /// 解析主题模式
  ThemeMode _parseThemeMode(String themeMode) {
    switch (themeMode.toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// 解析颜色
  Color _parseColor(String colorString) {
    try {
      if (colorString.startsWith('#')) {
        colorString = colorString.substring(1);
      }

      if (colorString.length == 6) {
        colorString = 'FF$colorString';
      }

      return Color(int.parse(colorString, radix: 16));
    } catch (e) {
      return AppConstants.primaryColor;
    }
  }
}
