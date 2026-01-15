// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../base/provider_base.dart';
import '../models/user_config_model.dart';
import '../models/behavior_types.dart';
import '../models/app_state.dart';
import '../models/app_settings_model.dart';
import '../models/filter_settings_model.dart';
import '../models/privacy_settings_model.dart';
import '../models/floating_action_models.dart';
import '../services/user_config_service.dart';
import '../services/floating_action_service.dart';
import '../services/content_capture_service.dart';
import '../services/behavior_log_service.dart';
import '../services/storage_service.dart';
import '../constants/app_constants.dart';

/// 应用主Provider - 管理全局应用状态
class AppProvider extends ProviderBase<AppState> {
  AppProvider() : super('app_provider') {
    // 延迟初始化，避免在build过程中调用notifyListeners
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initialize();
    });

    // 初始化悬浮窗和内容捕获服务的回调
    _initFloatingWindowCallbacks();
    _initContentCaptureCallbacks();

    // 初始化数据
    updateData(const AppState());
  }

  @override
  Future<void> fetchDataInternal() async {
    await initialize();
  }

  /// 获取用户配置
  UserConfigModel? get userConfig => data?.userConfig;

  /// 获取主题模式
  ThemeMode get themeMode => data?.themeMode ?? ThemeMode.system;

  /// 获取主色调
  Color get primaryColor => data?.primaryColor ?? AppConstants.primaryColor;

  /// 是否已初始化
  bool get isInitialized => data?.isInitialized ?? false;

  /// 悬浮窗是否激活
  bool get isFloatingWindowActive => data?.isFloatingWindowActive ?? false;

  /// 内容捕获是否激活
  bool get isContentCaptureActive => data?.isContentCaptureActive ?? false;

  /// 获取捕获的内容列表
  List<CapturedContent> get capturedContents => data?.capturedContents ?? [];

  /// 获取应用设置
  AppSettings get appSettings => data?.appSettings ?? AppSettings();

  /// 获取过滤设置
  FilterSettings get filterSettings => data?.filterSettings ?? FilterSettings();

  /// 获取隐私设置
  PrivacySettings get privacySettings =>
      data?.privacySettings ?? PrivacySettings();

  /// 初始化应用Provider
  Future<void> initialize() async {
    if (isInitialized) return;

    setLoading(true);

    try {
      await _loadUserConfig();
      _applyThemeSettings();

      final currentState = data ?? const AppState();
      updateData(currentState.copyWith(isInitialized: true));
      clearError();
    } catch (e) {
      setError('初始化失败: $e');
    } finally {
      setLoading(false);
    }
  }

  /// 加载用户配置
  Future<void> _loadUserConfig() async {
    final userConfig = await UserConfigService.getUserConfig();

    if (userConfig == null) {
      // 创建默认配置
      await UserConfigService.resetToDefault();
      final newConfig = await UserConfigService.getUserConfig();
      if (newConfig != null) {
        _applyAppSettings(newConfig.appSettings);
        await _restoreFloatingWindowState();
        await _restoreContentCaptureState();
        updateData(data!.copyWith(userConfig: newConfig));
      }
    } else {
      _applyAppSettings(userConfig.appSettings);
      await _restoreFloatingWindowState();
      await _restoreContentCaptureState();
      updateData(data!.copyWith(userConfig: userConfig));
    }
  }

  /// 应用主题设置
  void _applyThemeSettings() {
    final appSettings = data?.userConfig?.appSettings;
    if (appSettings != null) {
      final themeMode = _parseThemeMode(appSettings.themeMode);
      final primaryColor = _parseColor(appSettings.primaryColor);
      updateData(data!.copyWith(
        themeMode: themeMode,
        primaryColor: primaryColor,
      ));
    }
  }

  /// 应用应用设置
  void _applyAppSettings(AppSettings settings) {
    final themeMode = _parseThemeMode(settings.themeMode);
    final primaryColor = _parseColor(settings.primaryColor);

    updateData(data!.copyWith(
      themeMode: themeMode,
      primaryColor: primaryColor,
    ));

    // 应用系统UI样式
    _updateSystemUIOverlay();
  }

  /// 更新系统UI覆盖样式
  void _updateSystemUIOverlay() {
    final currentThemeMode = data?.themeMode ?? ThemeMode.system;
    final isDark = currentThemeMode == ThemeMode.dark ||
        (currentThemeMode == ThemeMode.system &&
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

  /// 更新应用设置
  Future<void> updateAppSettings(AppSettings settings) async {
    setLoading(true);

    try {
      await UserConfigService.updateAppSettings(settings);
      final newConfig = await UserConfigService.getUserConfig();
      updateData(data!.copyWith(userConfig: newConfig));

      _applyAppSettings(settings);
      clearError();
      notifyListeners();
    } catch (e) {
      setError('更新应用设置失败: $e');
    } finally {
      setLoading(false);
    }
  }

  /// 更新过滤设置
  Future<void> updateFilterSettings(FilterSettings settings) async {
    setLoading(true);

    try {
      await UserConfigService.updateFilterSettings(settings);
      final newConfig = await UserConfigService.getUserConfig();
      updateData(data!.copyWith(userConfig: newConfig));
      clearError();
      notifyListeners();
    } catch (e) {
      setError('更新过滤设置失败: $e');
    } finally {
      setLoading(false);
    }
  }

  /// 更新隐私设置
  Future<void> updatePrivacySettings(PrivacySettings settings) async {
    setLoading(true);

    try {
      await UserConfigService.updatePrivacySettings(settings);
      final newConfig = await UserConfigService.getUserConfig();
      updateData(data!.copyWith(userConfig: newConfig));
      clearError();
      notifyListeners();
    } catch (e) {
      setError('更新隐私设置失败: $e');
    } finally {
      setLoading(false);
    }
  }

  /// 切换主题模式
  Future<void> setThemeMode(ThemeMode mode) async {
    final currentSettings = appSettings;
    final newSettings = currentSettings.copyWith(
      themeMode: mode.toString().split('.').last,
    );
    await updateAppSettings(newSettings);
  }

  /// 设置主色调
  Future<void> setPrimaryColor(Color color) async {
    final currentSettings = appSettings;
    final newSettings = currentSettings.copyWith(
      primaryColor:
          '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}',
    );
    await updateAppSettings(newSettings);
  }

  /// 切换悬浮按钮显示
  Future<void> toggleFloatingButton() async {
    final currentSettings = appSettings;
    final newSettings = currentSettings.copyWith(
      enableFloatingButton: !currentSettings.enableFloatingButton,
    );
    await updateAppSettings(newSettings);

    // 根据新设置显示或隐藏悬浮窗
    if (newSettings.enableFloatingButton) {
      await showFloatingWindow();
    } else {
      await hideFloatingWindow();
    }
  }

  /// 初始化悬浮窗回调
  void _initFloatingWindowCallbacks() {
    FloatingActionService.instance.setActionCallback(
      (String actionType, Map<String, dynamic> actionData) {
        switch (actionType) {
          case 'report':
            _handleReportAction(actionData);
            break;
          case 'block':
            _handleBlockAction(actionData);
            break;
          case 'mark':
            _handleMarkAction(actionData);
            break;
          case 'openSettings':
            // 打开设置页面 - 需要通过路由导航
            break;
          case 'positionChanged':
            // 悬浮窗位置变化
            break;
        }
      },
    );
  }

  /// 初始化内容捕获回调
  void _initContentCaptureCallbacks() {
    ContentCaptureService.instance.setContentCaptureCallback(
      (CapturedContent content) {
        final newContents = List<CapturedContent>.from(capturedContents)
          ..add(content);
        updateData(data!.copyWith(capturedContents: newContents));
        notifyListeners();
      },
    );
  }

  /// 显示悬浮窗
  Future<bool> showFloatingWindow() async {
    try {
      final success = await FloatingActionService.instance.showFloatingWindow();
      if (success) {
        updateData(data!.copyWith(isFloatingWindowActive: true));
        await _saveFloatingWindowState();
        notifyListeners();
      }
      return success;
    } catch (e) {
      setError('显示悬浮窗失败: $e');
      return false;
    }
  }

  /// 隐藏悬浮窗
  Future<void> hideFloatingWindow() async {
    try {
      await FloatingActionService.instance.hideFloatingWindow();
      updateData(data!.copyWith(isFloatingWindowActive: false));
      await _saveFloatingWindowState();
      notifyListeners();
    } catch (e) {
      setError('隐藏悬浮窗失败: $e');
    }
  }

  /// 开始内容捕获
  Future<bool> startContentCapture() async {
    try {
      final success = await ContentCaptureService.instance.startCapture();
      if (success) {
        updateData(data!.copyWith(isContentCaptureActive: true));
        await _saveContentCaptureState();
        notifyListeners();
      }
      return success;
    } catch (e) {
      setError('开始内容捕获失败: $e');
      return false;
    }
  }

  /// 停止内容捕获
  Future<void> stopContentCapture() async {
    try {
      await ContentCaptureService.instance.stopCapture();
      updateData(data!.copyWith(
        isContentCaptureActive: false,
        capturedContents: [],
      ));
      await _saveContentCaptureState();
      notifyListeners();
    } catch (e) {
      setError('停止内容捕获失败: $e');
    }
  }

  /// 处理举报操作
  void _handleReportAction(Map<String, dynamic> actionData) async {
    final contentText = actionData['contentText'] as String?;
    final reason = actionData['reason'] as ReportReason?;

    if (contentText != null && reason != null) {
      try {
        await BehaviorLogService.logBehavior(
          userId: await _getCurrentUserId(),
          actionType: BehaviorType.report,
          content: contentText,
          contentType: ContentType.article,
          metadata: {
            'reportReason': reason.description,
          },
        );

        notifyListeners();
      } catch (e) {
        setError('记录举报行为失败: $e');
      }
    }
  }

  /// 处理屏蔽操作
  void _handleBlockAction(Map<String, dynamic> actionData) async {
    final contentText = actionData['contentText'] as String?;
    final blockType = actionData['blockType'] as BlockType?;

    if (contentText != null && blockType != null) {
      try {
        await BehaviorLogService.logBehavior(
          userId: await _getCurrentUserId(),
          actionType: BehaviorType.block,
          content: contentText,
          contentType: ContentType.article,
          metadata: {
            'blockType': blockType.description,
          },
        );

        notifyListeners();
      } catch (e) {
        setError('记录屏蔽行为失败: $e');
      }
    }
  }

  /// 处理标记操作
  void _handleMarkAction(Map<String, dynamic> actionData) async {
    final contentText = actionData['contentText'] as String?;
    final markType = actionData['markType'] as MarkType?;

    if (contentText != null && markType != null) {
      try {
        await BehaviorLogService.logBehavior(
          userId: await _getCurrentUserId(),
          actionType: markType.behaviorType,
          content: contentText,
          contentType: ContentType.article,
          metadata: {
            'markType': markType.description,
          },
        );

        notifyListeners();
      } catch (e) {
        setError('记录标记行为失败: $e');
      }
    }
  }

  /// 获取当前用户ID
  Future<String> _getCurrentUserId() async {
    return await StorageService.getUserId() ?? 'default_user';
  }

  /// 清除捕获的内容
  void clearCapturedContents() {
    updateData(data!.copyWith(capturedContents: []));
    notifyListeners();
  }

  /// 恢复悬浮窗状态
  Future<void> _restoreFloatingWindowState() async {
    if (data?.userConfig != null &&
        data!.userConfig!.appSettings.isFloatingWindowActive) {
      try {
        final success =
            await FloatingActionService.instance.showFloatingWindow();
        updateData(data!.copyWith(isFloatingWindowActive: success));
      } catch (e) {
        setError('恢复悬浮窗状态失败: $e');
        updateData(data!.copyWith(isFloatingWindowActive: false));
      }
    }
  }

  /// 恢复内容捕获状态
  Future<void> _restoreContentCaptureState() async {
    if (data?.userConfig != null &&
        data!.userConfig!.appSettings.isContentCaptureActive) {
      try {
        final success = await ContentCaptureService.instance.startCapture();
        updateData(data!.copyWith(isContentCaptureActive: success));
      } catch (e) {
        setError('恢复内容捕获状态失败: $e');
        updateData(data!.copyWith(isContentCaptureActive: false));
      }
    }
  }

  /// 保存悬浮窗状态
  Future<void> _saveFloatingWindowState() async {
    if (data?.userConfig != null) {
      try {
        final newSettings = data!.userConfig!.appSettings.copyWith(
          isFloatingWindowActive: data!.isFloatingWindowActive,
        );
        await UserConfigService.updateAppSettings(newSettings);
        final newConfig = await UserConfigService.getUserConfig();
        updateData(data!.copyWith(userConfig: newConfig));
      } catch (e) {
        setError('保存悬浮窗状态失败: $e');
      }
    }
  }

  /// 保存内容捕获状态
  Future<void> _saveContentCaptureState() async {
    if (data?.userConfig != null) {
      try {
        final newSettings = data!.userConfig!.appSettings.copyWith(
          isContentCaptureActive: data!.isContentCaptureActive,
        );
        await UserConfigService.updateAppSettings(newSettings);
        final newConfig = await UserConfigService.getUserConfig();
        updateData(data!.copyWith(userConfig: newConfig));
      } catch (e) {
        setError('保存内容捕获状态失败: $e');
      }
    }
  }

  /// 切换通知
  Future<void> toggleNotifications() async {
    final currentSettings = appSettings;
    final newSettings = currentSettings.copyWith(
      enableNotifications: !currentSettings.enableNotifications,
    );
    await updateAppSettings(newSettings);
  }

  /// 重置为默认设置
  Future<void> resetToDefault() async {
    setLoading(true);

    try {
      await UserConfigService.resetToDefault();
      await _loadUserConfig();
      _applyThemeSettings();
      clearError();
      notifyListeners();
    } catch (e) {
      setError('重置失败: $e');
    } finally {
      setLoading(false);
    }
  }

  /// 导出配置
  Future<Map<String, dynamic>> exportConfig() async {
    return await UserConfigService.exportUserConfig();
  }

  /// 导入配置
  Future<bool> importConfig(Map<String, dynamic> configData) async {
    setLoading(true);

    try {
      final success = await UserConfigService.importUserConfig(configData);
      if (success) {
        await _loadUserConfig();
        _applyThemeSettings();
        notifyListeners();
      }
      return success;
    } catch (e) {
      setError('导入配置失败: $e');
      return false;
    } finally {
      setLoading(false);
    }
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

  /// 显示错误对话框
  void showError(BuildContext context) {
    if (error != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('错误'),
          content: Text(error!),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                clearError();
              },
              child: const Text('确定'),
            ),
          ],
        ),
      );
    }
  }
}
