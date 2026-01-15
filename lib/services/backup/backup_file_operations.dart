// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../models/value_template_model.dart';
import 'backup_models.dart';

/// 备份文件操作模块
/// 负责文件的读写、路径管理等文件 I/O 操作
class BackupFileOperations {
  /// 导出数据到指定文件
  Future<String> exportBackup({
    required Map<String, dynamic> data,
    required String filename,
    String? customPath,
  }) async {
    try {
      final directory = customPath != null
          ? Directory(customPath)
          : await getApplicationDocumentsDirectory();

      final file = File('${directory.path}/$filename');

      // 转换为JSON
      final jsonString = const JsonEncoder.withIndent('  ').convert(data);

      // 写入文件
      await file.writeAsString(jsonString);

      return file.path;
    } catch (e) {
      throw BackupException('导出备份失败: $e');
    }
  }

  /// 从文件加载备份数据
  Future<BackupData> loadBackupData(String filePath) async {
    try {
      final file = File(filePath);

      if (!await file.exists()) {
        throw BackupException('备份文件不存在');
      }

      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      // 如果不是标准的BackupData格式，转换为BackupData
      if (!jsonData.containsKey('signature')) {
        return _convertLegacyFormat(jsonData);
      }

      // 验证备份文件
      _validateBackupData(jsonData);

      return BackupData.fromJson(jsonData);
    } catch (e) {
      throw BackupException('加载备份数据失败: $e');
    }
  }

  /// 从文件导入
  Future<BackupData> importFromFile(String filePath) async {
    try {
      final file = File(filePath);

      if (!await file.exists()) {
        throw BackupException('备份文件不存在');
      }

      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      // 验证备份文件
      _validateBackupData(jsonData);

      return BackupData.fromJson(jsonData);
    } catch (e) {
      throw BackupException('从文件导入失败: $e');
    }
  }

  /// 导出到文件
  Future<String> exportToFile(BackupData backupData,
      {String? customPath}) async {
    try {
      final directory = customPath != null
          ? Directory(customPath)
          : await getApplicationDocumentsDirectory();

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'value_filter_backup_$timestamp.json';
      final file = File('${directory.path}/$fileName');

      // 转换为JSON
      final jsonData = backupData.toJson();
      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);

      // 写入文件
      await file.writeAsString(jsonString);

      return file.path;
    } catch (e) {
      throw BackupException('导出到文件失败: $e');
    }
  }

  /// 删除备份文件
  Future<void> deleteBackupFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw BackupException('删除备份文件失败: $e');
    }
  }

  /// 转换旧格式备份数据
  BackupData _convertLegacyFormat(Map<String, dynamic> jsonData) {
    return BackupData(
      version: jsonData['version'] ?? '1.0.0',
      signature: 'VALUE_FILTER_BACKUP',
      timestamp: DateTime.parse(
          jsonData['exportTime'] ?? DateTime.now().toIso8601String()),
      valueTemplates: (jsonData['templates'] as List? ?? [])
          .map((t) => ValueTemplateModel.fromJson(t as Map<String, dynamic>))
          .toList(),
    );
  }

  /// 验证备份数据
  void _validateBackupData(Map<String, dynamic> data) {
    const backupSignature = 'VALUE_FILTER_BACKUP';

    if (data['signature'] != backupSignature) {
      throw BackupException('无效的备份文件格式');
    }

    if (data['version'] == null) {
      throw BackupException('备份文件缺少版本信息');
    }

    // 检查版本兼容性
    final backupVersion = data['version'] as String;
    if (!_isVersionCompatible(backupVersion)) {
      throw BackupException('备份文件版本不兼容: $backupVersion');
    }
  }

  /// 检查版本兼容性
  bool _isVersionCompatible(String version) {
    const supportedVersions = ['1.0.0'];
    return supportedVersions.contains(version);
  }
}
