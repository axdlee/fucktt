// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads

import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';

/// 任务队列管理器
///
/// 负责管理异步任务队列，包括任务添加、清理等
class PerformanceTaskManager {
  /// 待处理任务队列
  final List<Future> _pendingTasks = [];

  /// 最大待处理任务数
  static const int maxPendingTasks = 50;

  /// 最小保留任务数（清理时保留）
  static const int minTasksToKeep = 25;

  /// 添加异步任务
  void addTask(Future task) {
    _pendingTasks.add(task);
    task.whenComplete(() => _pendingTasks.remove(task));
  }

  /// 清理待处理任务
  ///
  /// 简化实现：清理超时任务
  void cleanupPendingTasks() {
    if (_pendingTasks.length > maxPendingTasks) {
      final tasksToKeep = _pendingTasks.take(minTasksToKeep).toList();
      _pendingTasks.clear();
      _pendingTasks.addAll(tasksToKeep);

      if (kDebugMode) {
        log('🧹 待处理任务清理完成，当前任务数: ${_pendingTasks.length}');
      }
    }
  }

  /// 在隔离线程中运行任务
  static Future<R> runInIsolate<T, R>(
    ComputeCallback<T, R> callback,
    T message,
  ) async {
    try {
      return await compute(callback, message);
    } catch (e) {
      if (kDebugMode) {
        log('隔离线程任务执行失败: $e');
      }
      rethrow;
    }
  }

  /// 批量处理任务
  static Future<List<R>> batchProcess<T, R>(
    List<T> items,
    Future<R> Function(T) processor, {
    int batchSize = 10,
  }) async {
    final results = <R>[];

    for (int i = 0; i < items.length; i += batchSize) {
      final end = (i + batchSize < items.length) ? i + batchSize : items.length;
      final batch = items.sublist(i, end);

      final batchResults = await Future.wait(
        batch.map(processor),
      );

      results.addAll(batchResults);

      // 添加小延迟避免阻塞UI
      if (i + batchSize < items.length) {
        await Future.delayed(const Duration(milliseconds: 10));
      }
    }

    return results;
  }

  /// 获取待处理任务数
  int get pendingTaskCount => _pendingTasks.length;

  /// 清空所有任务
  void clearAllTasks() {
    _pendingTasks.clear();
    if (kDebugMode) {
      log('🗑️ 所有任务已清空');
    }
  }
}
