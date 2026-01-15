// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../../models/user_config_model.dart';
import '../../models/app_settings_model.dart';

/// 状态管理器 - 负责悬浮窗和内容捕获状态的保存和恢复
class StateManager {
  /// 保存状态（悬浮窗或内容捕获）
  static Future<void> saveState({
    required bool isActive,
    required bool isFloatingWindow,
    required UserConfigModel userConfig,
    required Future<void> Function(AppSettings) updateSettings,
    required Future<void> Function() updateData,
  }) async {
    try {
      final newSettings = isFloatingWindow
          ? userConfig.appSettings.copyWith(isFloatingWindowActive: isActive)
          : userConfig.appSettings.copyWith(isContentCaptureActive: isActive);
      await updateSettings(newSettings);
      await updateData();
    } catch (e) {
      throw Exception('${isFloatingWindow ? '保存悬浮窗状态失败' : '保存内容捕获状态失败'}: $e');
    }
  }

  /// 保存悬浮窗状态
  static Future<void> saveFloatingWindowState({
    required bool isActive,
    required UserConfigModel userConfig,
    required Future<void> Function(AppSettings) updateSettings,
    required Future<void> Function() updateData,
  }) async =>
      saveState(
        isActive: isActive,
        isFloatingWindow: true,
        userConfig: userConfig,
        updateSettings: updateSettings,
        updateData: updateData,
      );

  /// 保存内容捕获状态
  static Future<void> saveContentCaptureState({
    required bool isActive,
    required UserConfigModel userConfig,
    required Future<void> Function(AppSettings) updateSettings,
    required Future<void> Function() updateData,
  }) async =>
      saveState(
        isActive: isActive,
        isFloatingWindow: false,
        userConfig: userConfig,
        updateSettings: updateSettings,
        updateData: updateData,
      );

  /// 恢复状态（悬浮窗或内容捕获）
  static Future<bool> restoreState({
    required bool isActive,
    required Future<bool> Function()? action,
  }) async =>
      isActive && action != null ? await action() : true;

  /// 恢复悬浮窗状态
  static Future<bool> restoreFloatingWindowState({
    required bool isActive,
    required Future<bool> Function() showFloatingWindow,
  }) async =>
      restoreState(isActive: isActive, action: showFloatingWindow);

  /// 恢复内容捕获状态
  static Future<bool> restoreContentCaptureState({
    required bool isActive,
    required Future<bool> Function() startCapture,
  }) async =>
      restoreState(isActive: isActive, action: startCapture);
}
