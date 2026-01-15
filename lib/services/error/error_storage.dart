// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';
import 'package:flutter/foundation.dart';
import '../../services/storage_service.dart';
import 'error_models.dart';

/// 错误存储管理
/// 负责错误日志的持久化和历史记录管理
class ErrorStorage {
  static const int maxStorageErrors = 100;
  static const String storageKey = 'error_logs';

  /// 检查存储服务是否可用
  Future<bool> _isStorageAvailable() async {
    try {
      final box = await StorageService.settingsBox;
      return box.isOpen;
    } catch (e) {
      return false;
    }
  }

  /// 保存错误到本地存储
  Future<void> saveErrorToStorage(AppError error) async {
    try {
      if (!await _isStorageAvailable()) {
        if (kDebugMode) {
          log('💾 存储服务不可用，跳过错误日志保存');
        }
        return;
      }

      final box = await StorageService.settingsBox;
      final existingLogs =
          box.get(storageKey, defaultValue: <String>[]) as List;
      existingLogs.add(error.toJson().toString());

      // 限制存储的错误数量
      if (existingLogs.length > maxStorageErrors) {
        existingLogs.removeAt(0);
      }

      await box.put(storageKey, existingLogs);
    } catch (e) {
      if (kDebugMode) {
        log('保存错误日志失败: $e');
      }
    }
  }

  /// 保存错误历史
  Future<void> saveErrorHistory(List<AppError> errors) async {
    try {
      if (!await _isStorageAvailable()) {
        if (kDebugMode) {
          log('💾 存储服务不可用，跳过保存错误历史');
        }
        return;
      }

      final logs = errors.map((error) => error.toJson().toString()).toList();
      final box = await StorageService.settingsBox;
      await box.put(storageKey, logs);
    } catch (e) {
      if (kDebugMode) {
        log('保存错误历史失败: $e');
      }
    }
  }

  /// 加载历史错误日志
  Future<List<AppError>> loadErrorHistory() async {
    try {
      if (!await _isStorageAvailable()) {
        if (kDebugMode) {
          log('💾 存储服务不可用，跳过加载错误历史');
        }
        return [];
      }

      final box = await StorageService.settingsBox;
      box.get(storageKey, defaultValue: <String>[]) as List;

      // 这里简化处理，实际应该解析JSON
      // 由于复杂性，暂时返回空列表
      return [];
    } catch (e) {
      if (kDebugMode) {
        log('加载错误历史失败: $e');
      }
      return [];
    }
  }

  /// 清除存储的错误日志
  Future<void> clearStoredErrors() async {
    try {
      if (!await _isStorageAvailable()) {
        return;
      }

      final box = await StorageService.settingsBox;
      await box.delete(storageKey);
    } catch (e) {
      if (kDebugMode) {
        log('清除错误日志失败: $e');
      }
    }
  }

  /// 导出错误日志
  Future<String> exportErrorLogs(List<AppError> errors) async {
    final logs = errors.map((error) => error.toJson()).toList();
    return logs.toString();
  }
}
