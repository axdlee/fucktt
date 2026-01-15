// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../storage_service.dart';
import '../user_config_service.dart';
import '../../models/ai_provider_model.dart';
import '../../models/value_template_model.dart';
import '../../models/prompt_template_model.dart';
import 'backup_models.dart';
import 'backup_file_operations.dart';

/// 备份数据管理模块
/// 负责数据的导出、导入、恢复等业务逻辑
class BackupDataManager {
  static const String _backupVersion = '1.0.0';
  static const String _backupSignature = 'VALUE_FILTER_BACKUP';

  final BackupFileOperations _fileOps;

  BackupDataManager({BackupFileOperations? fileOps})
      : _fileOps = fileOps ?? BackupFileOperations();

  /// 导出所有配置数据
  Future<BackupData> exportAllData() async {
    try {
      // 获取用户配置
      final userConfig = await UserConfigService.getUserConfig();

      // 获取AI服务提供商
      final aiBox = await StorageService.aiProviderBox;
      final aiProviders = aiBox.values.toList();

      // 获取价值观模板
      final valueBox = await StorageService.valueTemplateBox;
      final valueTemplates = valueBox.values.toList();

      // 获取Prompt模板
      final promptBox = await StorageService.promptTemplateBox;
      final promptTemplates = promptBox.values.toList();

      // 获取设置数据
      final settingsBox = await StorageService.settingsBox;
      final settings = Map<String, dynamic>.from(settingsBox.toMap());

      // 创建备份数据
      final backupData = BackupData(
        version: _backupVersion,
        signature: _backupSignature,
        timestamp: DateTime.now(),
        userConfig: userConfig,
        aiProviders: aiProviders.cast<AIProviderModel>(),
        valueTemplates: valueTemplates.cast<ValueTemplateModel>(),
        promptTemplates: promptTemplates.cast<PromptTemplateModel>(),
        settings: settings,
        metadata: {
          'deviceInfo': await _getDeviceInfo(),
          'appVersion': '1.0.0',
          'exportedBy': 'user',
        },
      );

      return backupData;
    } catch (e) {
      throw BackupException('导出数据失败: $e');
    }
  }

  /// 应用备份数据
  Future<void> applyBackupData(
    BackupData backupData, {
    bool restoreUserConfig = true,
    bool restoreAIProviders = true,
    bool restoreValueTemplates = true,
    bool restorePromptTemplates = true,
    bool restoreSettings = true,
  }) async {
    try {
      // 备份当前数据（以防恢复失败）
      final currentBackup = await exportAllData();

      try {
        // 恢复用户配置
        if (restoreUserConfig && backupData.userConfig != null) {
          await UserConfigService.saveUserConfig(backupData.userConfig!);
        }

        // 恢复AI服务提供商
        if (restoreAIProviders && backupData.aiProviders.isNotEmpty) {
          final aiBox = await StorageService.aiProviderBox;
          await aiBox.clear();
          for (final provider in backupData.aiProviders) {
            await aiBox.put(provider.id, provider);
          }
        }

        // 恢复价值观模板
        if (restoreValueTemplates && backupData.valueTemplates.isNotEmpty) {
          final valueBox = await StorageService.valueTemplateBox;
          await valueBox.clear();
          for (final template in backupData.valueTemplates) {
            await valueBox.put(template.id, template);
          }
        }

        // 恢复Prompt模板
        if (restorePromptTemplates && backupData.promptTemplates.isNotEmpty) {
          final promptBox = await StorageService.promptTemplateBox;
          await promptBox.clear();
          for (final template in backupData.promptTemplates) {
            await promptBox.put(template.id, template);
          }
        }

        // 恢复设置
        if (restoreSettings && backupData.settings.isNotEmpty) {
          final settingsBox = await StorageService.settingsBox;
          await settingsBox.clear();
          for (final entry in backupData.settings.entries) {
            await settingsBox.put(entry.key, entry.value);
          }
        }
      } catch (e) {
        // 恢复失败，回滚到之前的数据
        await _rollbackData(currentBackup);
        throw BackupException('应用备份数据失败，已回滚: $e');
      }
    } catch (e) {
      throw BackupException('应用备份数据失败: $e');
    }
  }

  /// 创建快速备份
  Future<String> createQuickBackup() async {
    try {
      final backupData = await exportAllData();
      return await _fileOps.exportToFile(backupData);
    } catch (e) {
      throw BackupException('创建快速备份失败: $e');
    }
  }

  /// 验证备份兼容性
  Future<Map<String, dynamic>> validateBackup(BackupData backupData) async {
    final issues = <String>[];

    // 检查版本兼容性
    if (!_isVersionCompatible(backupData.version)) {
      issues.add('备份版本 ${backupData.version} 不兼容');
    }

    // 检查数据完整性
    if (backupData.aiProviders.isEmpty &&
        backupData.valueTemplates.isEmpty &&
        backupData.promptTemplates.isEmpty) {
      issues.add('备份数据为空');
    }

    // 检查时间戳
    if (backupData.timestamp.isAfter(DateTime.now())) {
      issues.add('备份时间戳异常');
    }

    return {
      'isValid': issues.isEmpty,
      'issues': issues,
      'summary': backupData.getSummary(),
    };
  }

  /// 获取备份统计信息
  Map<String, dynamic> getBackupStatistics(BackupData backupData) {
    return {
      'totalItems': backupData.aiProviders.length +
          backupData.valueTemplates.length +
          backupData.promptTemplates.length,
      'aiProviders': backupData.aiProviders.length,
      'valueTemplates': backupData.valueTemplates.length,
      'promptTemplates': backupData.promptTemplates.length,
      'settingsCount': backupData.settings.length,
      'timestamp': backupData.timestamp,
      'version': backupData.version,
    };
  }

  /// 回滚数据
  Future<void> _rollbackData(BackupData rollbackData) async {
    await applyBackupData(
      rollbackData,
      restoreUserConfig: true,
      restoreAIProviders: true,
      restoreValueTemplates: true,
      restorePromptTemplates: true,
      restoreSettings: true,
    );
  }

  /// 获取设备信息
  Future<Map<String, dynamic>> _getDeviceInfo() async {
    try {
      // 这里应该获取真实的设备信息，为了简化，返回模拟数据
      // 实际项目中可以使用 device_info_plus 包
      return {
        'platform': 'unknown',
        'version': 'unknown',
        'locale': 'unknown',
      };
    } catch (e) {
      return {'error': 'Unable to get device info'};
    }
  }

  /// 检查版本兼容性
  bool _isVersionCompatible(String version) {
    // 简单的版本检查，实际应用中可能需要更复杂的逻辑
    const supportedVersions = ['1.0.0'];
    return supportedVersions.contains(version);
  }
}
