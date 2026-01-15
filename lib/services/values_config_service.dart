// ignore_for_file: prefer_final_locals, use_build_context_synchronously
import 'package:flutter/material.dart';

import '../../providers/values_provider.dart';
import '../../services/data_backup_service.dart';
import '../widgets/molecular/values_config_dialogs.dart';

/// 价值观配置服务
///
/// 处理价值观配置的导出、导入、重置等操作
class ValuesConfigService {
  /// 导出价值观配置
  static Future<void> exportValues(
    BuildContext context,
    ValuesProvider valuesProvider,
  ) async {
    try {
      final exportData = {
        'version': '1.0.0',
        'exportTime': DateTime.now().toIso8601String(),
        'templates': valuesProvider.templates.map((t) => t.toJson()).toList(),
        'userProfile': valuesProvider.userProfile?.toJson(),
      };

      final backupService = DataBackupService.instance;
      await backupService.exportBackup(
        data: exportData,
        filename: 'values_config_${DateTime.now().millisecondsSinceEpoch}.json',
      );

      ValuesConfigDialogs.showSuccessSnackBar(context, '价值观配置导出成功');
    } catch (e) {
      ValuesConfigDialogs.showErrorSnackBar(context, '导出失败：$e');
    }
  }

  /// 导入价值观配置
  static Future<void> importValues(
    BuildContext context,
    ValuesProvider valuesProvider,
  ) async {
    final confirmed =
        await ValuesConfigDialogs.showImportConfirmDialog(context);
    if (!confirmed) return;

    try {
      final backupService = DataBackupService.instance;
      final backupFiles = await backupService.getBackupFiles();

      if (backupFiles.isEmpty) {
        ValuesConfigDialogs.showWarningSnackBar(context, '没有找到备份文件');
        return;
      }

      final latestBackup = backupFiles.first;
      final backupData =
          await backupService.loadBackupData(latestBackup.filePath);

      if (backupData.valueTemplates.isNotEmpty) {
        await valuesProvider.importTemplates(backupData.valueTemplates);
      }

      ValuesConfigDialogs.showSuccessSnackBar(context, '价值观配置导入成功');
    } catch (e) {
      ValuesConfigDialogs.showErrorSnackBar(context, '导入失败：$e');
    }
  }

  /// 重置为默认
  static Future<void> resetToDefault(
    BuildContext context,
    ValuesProvider valuesProvider,
  ) async {
    final confirmed = await ValuesConfigDialogs.showResetConfirmDialog(context);
    if (!confirmed) return;

    try {
      await valuesProvider.resetToDefaults();
      ValuesConfigDialogs.showSuccessSnackBar(context, '已重置为默认设置');
    } catch (e) {
      ValuesConfigDialogs.showErrorSnackBar(context, '重置失败：$e');
    }
  }

  /// 格式化日期时间
  static String formatDateTime(String? dateTimeString) {
    if (dateTimeString == null) return '未知';
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return '格式错误';
    }
  }
}
