// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'storage/hive_adapter_registry.dart';
import 'storage/box_initializer.dart';
import 'storage/default_data_initializer.dart';
import 'storage/data_maintenance.dart';
import 'storage/data_export_import.dart';
import '../../models/user_config_model.dart';
import '../../models/ai_provider_model.dart';
import '../../models/value_template_model.dart';
import '../../models/prompt_template_model.dart';
import '../../models/behavior_log_model.dart';
import '../../models/content_analysis_model.dart';
import '../../models/ai_insight_model.dart';

/// 本地存储服务 - 统一管理所有Hive数据库操作
class StorageService {
  // 单例模式
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  // 初始化状态标志
  static bool _isInitialized = false;

  /// 初始化存储服务
  static Future<void> init({bool initializeDefaults = true}) async {
    // 如果已经初始化，直接返回
    if (_isInitialized) {
      log('存储服务已初始化，跳过重复初始化', name: 'StorageService');
      return;
    }

    try {
      // 注册Hive适配器（如果尚未注册）
      if (!Hive.isAdapterRegistered(1)) {
        await HiveAdapterRegistry.registerAllAdapters();
      }

      // 打开数据库Box
      await BoxInitializer.openBoxes();

      // 初始化默认数据（可选）
      if (initializeDefaults) {
        await DefaultDataInitializer.initialize();
      }

      _isInitialized = true;
      log('存储服务初始化成功', name: 'StorageService');
    } catch (e) {
      log('存储服务初始化失败: $e', name: 'StorageService', level: 1000);

      if (kIsWeb) {
        // Web环境下的降级处理
        log('Web环境检测到，尝试降级处理...', name: 'StorageService');
        await _initializeWebFallback();
        _isInitialized = true;
      } else {
        rethrow;
      }
    }
  }

  /// 重置存储服务（仅用于测试）
  static Future<void> reset() async {
    _isInitialized = false;
  }

  /// Web环境下的降级初始化
  static Future<void> _initializeWebFallback() async {
    try {
      log('Web环境下尝试打开Box...');
      await BoxInitializer.openWebBoxes();
      log('Web环境降级初始化完成', name: 'StorageService');
    } catch (e) {
      log('Web降级初始化失败: $e', name: 'StorageService', level: 1000);
      log('使用紧急模式，某些功能可能不可用', name: 'StorageService', level: 900);
    }
  }

  // ========== Box Getter 代理 ==========

  static Future<Box<UserConfigModel>> get userConfigBox =>
      BoxInitializer.userConfigBox;
  static Future<Box<AIProviderModel>> get aiProviderBox =>
      BoxInitializer.aiProviderBox;
  static Future<Box<ValueTemplateModel>> get valueTemplateBox =>
      BoxInitializer.valueTemplateBox;
  static Future<Box<PromptTemplateModel>> get promptTemplateBox =>
      BoxInitializer.promptTemplateBox;
  static Future<Box<BehaviorLogModel>> get behaviorLogBox =>
      BoxInitializer.behaviorLogBox;
  static Future<Box<ContentAnalysisResult>> get analysisResultBox =>
      BoxInitializer.analysisResultBox;
  static Future<Box<AIInsightModel>> get aiInsightBox =>
      BoxInitializer.aiInsightBox;
  static Future<Box<dynamic>> get settingsBox => BoxInitializer.settingsBox;
  static Future<Box<dynamic>> get cacheBox => BoxInitializer.cacheBox;
  static Future<Box<dynamic>> get blacklistBox => BoxInitializer.blacklistBox;
  static Future<Box<dynamic>> get whitelistBox => BoxInitializer.whitelistBox;

  // ========== 数据维护方法代理 ==========

  /// 清理过期数据
  static Future<Map<String, int>> cleanupExpiredData(
          {int retentionDays = 30}) =>
      DataMaintenance.cleanupExpiredData(retentionDays: retentionDays);

  /// 清空所有数据（危险操作）
  static Future<void> clearAllData() => DataMaintenance.clearAllData();

  /// 获取数据统计信息
  static Future<Map<String, int>> getDataStatistics() =>
      DataMaintenance.getDataStatistics();

  /// 清空缓存
  static Future<void> clearCache() => DataMaintenance.clearCache();

  /// 获取用户ID
  static Future<String?> getUserId() => DataMaintenance.getUserId();

  /// 设置用户ID
  static Future<void> setUserId(String userId) =>
      DataMaintenance.setUserId(userId);

  /// 生成新的用户ID
  static String generateUserId() => DataMaintenance.generateUserId();

  // ========== 数据导出导入方法代理 ==========

  /// 导出数据
  static Future<Map<String, dynamic>> exportData() =>
      DataExportImport.exportData();

  /// 导入数据
  static Future<void> importData(Map<String, dynamic> data) =>
      DataExportImport.importData(data);

  /// 验证备份数据
  static bool validateBackupData(Map<String, dynamic> data) =>
      DataExportImport.validateBackupData(data);

  /// 获取备份摘要信息
  static Map<String, dynamic> getBackupSummary(Map<String, dynamic> data) =>
      DataExportImport.getBackupSummary(data);

  // ========== 资源管理 ==========

  /// 关闭所有Box
  static Future<void> dispose() async {
    await BoxInitializer.closeAllBoxes();
  }

  /// 检查适配器是否已注册
  static bool isAdapterRegistered(int typeId) {
    return HiveAdapterRegistry.isAdapterRegistered(typeId);
  }

  /// 获取注册的适配器数量
  static int get registeredAdapterCount {
    return HiveAdapterRegistry.registeredCount;
  }
}
