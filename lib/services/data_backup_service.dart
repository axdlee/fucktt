// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'backup/backup_models.dart';
import 'backup/backup_file_operations.dart';
import 'backup/backup_data_manager.dart';
import 'backup/backup_maintenance.dart';

/// 数据导出导入服务
/// Facade 模式 - 统一对外接口，内部委托给专门的管理模块
class DataBackupService {
  static const String _backupVersion = '1.0.0';
  static const String _backupSignature = 'VALUE_FILTER_BACKUP';

  static DataBackupService? _instance;
  static DataBackupService get instance => _instance ??= DataBackupService._();

  DataBackupService._() {
    _fileOps = BackupFileOperations();
    _dataManager = BackupDataManager(fileOps: _fileOps);
    _maintenance = BackupMaintenance(fileOps: _fileOps);
  }

  // 子模块实例
  late final BackupFileOperations _fileOps;
  late final BackupDataManager _dataManager;
  late final BackupMaintenance _maintenance;

  /// 导出数据到指定文件
  Future<String> exportBackup({
    required Map<String, dynamic> data,
    required String filename,
    String? customPath,
  }) async {
    return await _fileOps.exportBackup(
      data: data,
      filename: filename,
      customPath: customPath,
    );
  }

  /// 从文件加载备份数据
  Future<BackupData> loadBackupData(String filePath) async {
    return await _fileOps.loadBackupData(filePath);
  }

  /// 导出所有配置数据
  Future<BackupData> exportAllData() async {
    return await _dataManager.exportAllData();
  }

  /// 导出到文件
  Future<String> exportToFile(BackupData backupData,
      {String? customPath}) async {
    return await _fileOps.exportToFile(backupData, customPath: customPath);
  }

  /// 从文件导入
  Future<BackupData> importFromFile(String filePath) async {
    return await _fileOps.importFromFile(filePath);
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
    await _dataManager.applyBackupData(
      backupData,
      restoreUserConfig: restoreUserConfig,
      restoreAIProviders: restoreAIProviders,
      restoreValueTemplates: restoreValueTemplates,
      restorePromptTemplates: restorePromptTemplates,
      restoreSettings: restoreSettings,
    );
  }

  /// 创建快速备份
  Future<String> createQuickBackup() async {
    return await _dataManager.createQuickBackup();
  }

  /// 获取备份文件列表
  Future<List<BackupFileInfo>> getBackupFiles() async {
    return await _maintenance.getBackupFiles();
  }

  /// 删除备份文件
  Future<void> deleteBackupFile(String filePath) async {
    await _fileOps.deleteBackupFile(filePath);
  }

  /// 清理旧的备份文件
  Future<void> cleanupOldBackups({int keepCount = 5}) async {
    await _maintenance.cleanupOldBackups(keepCount: keepCount);
  }

  /// 验证备份兼容性
  Future<Map<String, dynamic>> validateBackup(BackupData backupData) async {
    return await _dataManager.validateBackup(backupData);
  }

  /// 获取备份统计信息
  Map<String, dynamic> getBackupStatistics(BackupData backupData) {
    return _dataManager.getBackupStatistics(backupData);
  }

  /// 获取存储使用情况
  Future<Map<String, dynamic>> getStorageUsage() async {
    return await _maintenance.getStorageUsage();
  }

  /// 检查备份完整性
  Future<Map<String, dynamic>> checkBackupIntegrity(String filePath) async {
    return await _maintenance.checkBackupIntegrity(filePath);
  }

  /// 删除所有备份文件
  Future<int> deleteAllBackups() async {
    return await _maintenance.deleteAllBackups();
  }

  /// 生成备份报告
  Future<Map<String, dynamic>> generateBackupReport() async {
    return await _maintenance.generateBackupReport();
  }

  /// 获取备份版本
  String get backupVersion => _backupVersion;

  /// 获取备份签名
  String get backupSignature => _backupSignature;

  /// 验证备份数据（内部方法，供子模块使用）
  void validateBackupData(Map<String, dynamic> data) {
    if (data['signature'] != _backupSignature) {
      throw BackupException('无效的备份文件格式');
    }

    if (data['version'] == null) {
      throw BackupException('备份文件缺少版本信息');
    }

    final backupVersion = data['version'] as String;
    if (!_isVersionCompatible(backupVersion)) {
      throw BackupException('备份文件版本不兼容: $backupVersion');
    }
  }

  /// 检查版本兼容性
  bool isVersionCompatible(String version) {
    return _isVersionCompatible(version);
  }

  /// 内部方法：检查版本兼容性
  bool _isVersionCompatible(String version) {
    const supportedVersions = ['1.0.0'];
    return supportedVersions.contains(version);
  }
}
