// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';
import 'box_initializer.dart';
import '../../models/user_config_model.dart';

/// 数据导出导入器
///
/// 负责数据的备份和恢复功能
class DataExportImport {
  /// 导出数据
  static Future<Map<String, dynamic>> exportData() async {
    log('📤 开始导出数据...');

    final userConfigBox = await BoxInitializer.userConfigBox;
    final aiProviderBox = await BoxInitializer.aiProviderBox;
    final valueTemplateBox = await BoxInitializer.valueTemplateBox;
    final promptTemplateBox = await BoxInitializer.promptTemplateBox;
    final settingsBox = await BoxInitializer.settingsBox;

    final exportData = {
      'userConfig': userConfigBox.toMap(),
      'aiProviders': aiProviderBox.toMap(),
      'valueTemplates': valueTemplateBox.toMap(),
      'promptTemplates': promptTemplateBox.toMap(),
      'settings': settingsBox.toMap(),
      'exportTime': DateTime.now().toIso8601String(),
      'version': '1.0.0',
    };

    log('✅ 数据导出完成 (${exportData.length} 项)');
    return exportData;
  }

  /// 导入数据
  static Future<void> importData(Map<String, dynamic> data) async {
    try {
      log('📥 开始导入数据...');

      // 验证数据格式
      if (!data.containsKey('version') || !data.containsKey('exportTime')) {
        throw Exception('无效的备份数据格式');
      }

      final backupVersion = data['version'] as String;
      final exportTime = data['exportTime'] as String;
      log('备份数据版本: $backupVersion, 导出时间: $exportTime');

      // 清空现有数据
      log('清空现有数据...');
      final userConfigBox = await BoxInitializer.userConfigBox;
      final aiProviderBox = await BoxInitializer.aiProviderBox;
      final valueTemplateBox = await BoxInitializer.valueTemplateBox;
      final promptTemplateBox = await BoxInitializer.promptTemplateBox;
      final settingsBox = await BoxInitializer.settingsBox;

      await userConfigBox.clear();
      await aiProviderBox.clear();
      await valueTemplateBox.clear();
      await promptTemplateBox.clear();

      // 恢复用户配置
      if (data.containsKey('userConfig')) {
        final configs = data['userConfig'] as Map;
        log('恢复用户配置 (${configs.length} 条)...');
        for (final entry in configs.entries) {
          if (entry.value is UserConfigModel) {
            await userConfigBox.put(entry.key, entry.value);
          }
        }
      }

      // 恢复AI提供商（需要根据实际情况处理）
      if (data.containsKey('aiProviders')) {
        final providers = data['aiProviders'] as Map;
        log('恢复AI提供商 (${providers.length} 条)...');
        for (final entry in providers.entries) {
          // 注意：这里需要根据实际的模型类型进行转换
          await aiProviderBox.put(entry.key, entry.value);
        }
      }

      // 恢复价值观模板
      if (data.containsKey('valueTemplates')) {
        final templates = data['valueTemplates'] as Map;
        log('恢复价值观模板 (${templates.length} 条)...');
        for (final entry in templates.entries) {
          await valueTemplateBox.put(entry.key, entry.value);
        }
      }

      // 恢复Prompt模板
      if (data.containsKey('promptTemplates')) {
        final templates = data['promptTemplates'] as Map;
        log('恢复Prompt模板 (${templates.length} 条)...');
        for (final entry in templates.entries) {
          await promptTemplateBox.put(entry.key, entry.value);
        }
      }

      // 恢复设置
      if (data.containsKey('settings')) {
        final settings = data['settings'] as Map;
        log('恢复设置 (${settings.length} 条)...');
        for (final entry in settings.entries) {
          await settingsBox.put(entry.key, entry.value);
        }
      }

      log('✅ 数据导入完成');
    } catch (e) {
      log('❌ 数据导入失败: $e', level: 1000);
      rethrow;
    }
  }

  /// 验证备份数据
  static bool validateBackupData(Map<String, dynamic> data) {
    try {
      // 检查必需字段
      if (!data.containsKey('version') ||
          !data.containsKey('exportTime') ||
          data['version'] is! String ||
          data['exportTime'] is! String) {
        return false;
      }

      // 验证版本格式（简单检查）
      final version = data['version'] as String;
      if (!RegExp(r'^\d+\.\d+\.\d+$').hasMatch(version)) {
        log('警告：备份版本格式可能不正确: $version');
      }

      // 验证导出时间格式
      final exportTime = data['exportTime'] as String;
      DateTime.parse(exportTime); // 会抛出异常如果格式不正确

      return true;
    } catch (e) {
      log('备份数据验证失败: $e');
      return false;
    }
  }

  /// 获取备份摘要信息
  static Map<String, dynamic> getBackupSummary(Map<String, dynamic> data) {
    return {
      'version': data['version'] ?? '未知',
      'exportTime': data['exportTime'] ?? '未知',
      'userConfigs': (data['userConfig'] as Map?)?.length ?? 0,
      'aiProviders': (data['aiProviders'] as Map?)?.length ?? 0,
      'valueTemplates': (data['valueTemplates'] as Map?)?.length ?? 0,
      'promptTemplates': (data['promptTemplates'] as Map?)?.length ?? 0,
      'settings': (data['settings'] as Map?)?.length ?? 0,
    };
  }
}
