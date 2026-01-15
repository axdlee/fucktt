// ignore_for_file: avoid_dynamic_calls
import '../../services/user_config_service.dart';
import '../../models/user_config_model.dart';

/// 配置管理器 - 处理配置导入导出和重置
class ConfigManager {
  /// 重置为默认配置
  static Future<void> resetToDefault({
    required void Function(bool) setLoading,
    required Future<UserConfigModel?> Function() loadUserConfig,
    required Function applyThemeSettings,
    required Function clearError,
    required Function notifyListeners,
    required Function setError,
  }) async {
    setLoading(true);
    try {
      await UserConfigService.resetToDefault();
      await loadUserConfig();
      applyThemeSettings();
      clearError();
      notifyListeners();
    } catch (e) {
      setError('重置失败: $e');
    } finally {
      setLoading(false);
    }
  }

  /// 导出配置
  static Future<Map<String, dynamic>> exportConfig() async {
    return await UserConfigService.exportUserConfig();
  }

  /// 导入配置
  static Future<bool> importConfig(
    Map<String, dynamic> configData, {
    required void Function(bool) setLoading,
    required Future<UserConfigModel?> Function() loadUserConfig,
    required Function applyThemeSettings,
    required Function notifyListeners,
    required Function setError,
  }) async {
    setLoading(true);
    try {
      final success = await UserConfigService.importUserConfig(configData);
      if (success) {
        await loadUserConfig();
        applyThemeSettings();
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
}
