// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'backup_models.dart';
import 'backup_file_operations.dart';

/// 备份维护模块
/// 负责备份文件的清理、列表管理等维护操作
class BackupMaintenance {
  final BackupFileOperations _fileOps;

  BackupMaintenance({BackupFileOperations? fileOps})
      : _fileOps = fileOps ?? BackupFileOperations();

  /// 获取备份文件列表
  Future<List<BackupFileInfo>> getBackupFiles() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final files = await directory.list().toList();

      final backupFiles = <BackupFileInfo>[];

      for (final file in files) {
        if (file is File && file.path.contains('value_filter_backup_')) {
          try {
            final stat = await file.stat();
            final fileName = file.uri.pathSegments.last;

            // 尝试读取备份文件的元数据
            BackupMetadata? metadata;
            try {
              final content = await file.readAsString();
              final jsonData = jsonDecode(content) as Map<String, dynamic>;
              metadata = BackupMetadata.fromJson(jsonData);
            } catch (e) {
              // 忽略无法解析的文件
              continue;
            }

            backupFiles.add(BackupFileInfo(
              fileName: fileName,
              filePath: file.path,
              fileSize: stat.size,
              createdAt: stat.modified,
              metadata: metadata,
            ));
          } catch (e) {
            // 忽略无法访问的文件
            continue;
          }
        }
      }

      // 按创建时间排序（最新的在前）
      backupFiles.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return backupFiles;
    } catch (e) {
      throw BackupException('获取备份文件列表失败: $e');
    }
  }

  /// 清理旧的备份文件
  Future<void> cleanupOldBackups({int keepCount = 5}) async {
    try {
      final backupFiles = await getBackupFiles();

      if (backupFiles.length > keepCount) {
        final filesToDelete = backupFiles.skip(keepCount);

        for (final fileInfo in filesToDelete) {
          await _fileOps.deleteBackupFile(fileInfo.filePath);
        }
      }
    } catch (e) {
      throw BackupException('清理旧备份失败: $e');
    }
  }

  /// 获取存储使用情况
  Future<Map<String, dynamic>> getStorageUsage() async {
    try {
      final backupFiles = await getBackupFiles();

      final totalSize = backupFiles.fold<int>(
        0,
        (sum, fileInfo) => sum + fileInfo.fileSize,
      );

      final oldest = backupFiles.isNotEmpty
          ? backupFiles
              .reduce((a, b) => a.createdAt.isBefore(b.createdAt) ? a : b)
          : null;

      final newest = backupFiles.isNotEmpty
          ? backupFiles
              .reduce((a, b) => a.createdAt.isAfter(b.createdAt) ? a : b)
          : null;

      return {
        'backupCount': backupFiles.length,
        'totalSize': totalSize,
        'totalSizeFormatted': _formatSize(totalSize),
        'oldestBackup': oldest?.createdAt.toIso8601String(),
        'newestBackup': newest?.createdAt.toIso8601String(),
      };
    } catch (e) {
      throw BackupException('获取存储使用情况失败: $e');
    }
  }

  /// 检查备份完整性
  Future<Map<String, dynamic>> checkBackupIntegrity(String filePath) async {
    try {
      final file = File(filePath);

      if (!await file.exists()) {
        return {
          'isValid': false,
          'error': '文件不存在',
        };
      }

      // 读取并解析文件
      final content = await file.readAsString();
      final jsonData = jsonDecode(content) as Map<String, dynamic>;

      // 验证基本结构
      final issues = <String>[];

      if (!jsonData.containsKey('signature')) {
        issues.add('缺少签名字段');
      }

      if (!jsonData.containsKey('version')) {
        issues.add('缺少版本字段');
      }

      if (!jsonData.containsKey('timestamp')) {
        issues.add('缺少时间戳字段');
      }

      // 验证时间戳
      if (jsonData.containsKey('timestamp')) {
        try {
          DateTime.parse(jsonData['timestamp'] as String);
        } catch (e) {
          issues.add('时间戳格式无效');
        }
      }

      // 验证数据完整性
      if (jsonData.containsKey('aiProviders')) {
        final providers = jsonData['aiProviders'] as List?;
        if (providers == null || providers.isEmpty) {
          issues.add('AI服务提供商数据为空');
        }
      }

      if (jsonData.containsKey('valueTemplates')) {
        final templates = jsonData['valueTemplates'] as List?;
        if (templates == null || templates.isEmpty) {
          issues.add('价值观模板数据为空');
        }
      }

      return {
        'isValid': issues.isEmpty,
        'issues': issues,
        'fileSize': await file.length(),
        'fileSizeFormatted': _formatSize(await file.length()),
      };
    } catch (e) {
      return {
        'isValid': false,
        'error': e.toString(),
      };
    }
  }

  /// 删除所有备份文件
  Future<int> deleteAllBackups() async {
    try {
      final backupFiles = await getBackupFiles();

      for (final fileInfo in backupFiles) {
        await _fileOps.deleteBackupFile(fileInfo.filePath);
      }

      return backupFiles.length;
    } catch (e) {
      throw BackupException('删除所有备份失败: $e');
    }
  }

  /// 格式化文件大小
  String _formatSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  /// 生成备份报告
  Future<Map<String, dynamic>> generateBackupReport() async {
    try {
      final backupFiles = await getBackupFiles();
      final storageUsage = await getStorageUsage();

      // 分析备份趋势
      final backupsByDate = <String, int>{};
      for (final file in backupFiles) {
        final dateKey = _formatDateKey(file.createdAt);
        backupsByDate[dateKey] = (backupsByDate[dateKey] ?? 0) + 1;
      }

      return {
        'storageUsage': storageUsage,
        'backupFiles': backupFiles.length,
        'backupsByDate': backupsByDate,
        'reportGeneratedAt': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      throw BackupException('生成备份报告失败: $e');
    }
  }

  /// 格式化日期键
  String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
