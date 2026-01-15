// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads

import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';

import 'performance_models.dart';

/// 性能监控管理器
///
/// 负责监控应用性能指标，包括内存使用、缓存大小、任务队列等
class PerformanceMonitor {
  /// 性能监控数据
  final List<PerformanceMetric> _metrics = [];

  /// 监控定时器
  Timer? _monitorTimer;

  /// 是否正在监控
  bool _isMonitoring = false;

  /// 最大监控记录数
  static const int maxMetricsCount = 100;

  /// 设置性能监控
  Future<void> setupPerformanceMonitoring({
    required int cacheSize,
    required int pendingTaskCount,
    required void Function(List<String>) onCleanupCache,
  }) async {
    if (kDebugMode) {
      _isMonitoring = true;
      _monitorTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _collectPerformanceMetrics(
            cacheSize, pendingTaskCount, onCleanupCache),
      );
    }
  }

  /// 收集性能指标
  void _collectPerformanceMetrics(
    int cacheSize,
    int pendingTaskCount,
    void Function(List<String>) onCleanupCache,
  ) {
    final now = DateTime.now();
    final memory = _getMemoryUsage(cacheSize);

    final metric = PerformanceMetric(
      timestamp: now,
      memoryUsageMB: memory,
      cacheItemCount: cacheSize,
      pendingTaskCount: pendingTaskCount,
    );

    _metrics.add(metric);

    // 只保留最近100条记录
    if (_metrics.length > maxMetricsCount) {
      _metrics.removeAt(0);
    }

    // 检查性能警告
    _checkPerformanceWarnings(metric, onCleanupCache);
  }

  /// 获取内存使用情况 (简化实现)
  double _getMemoryUsage(int cacheSize) {
    // 在实际应用中，可以使用平台特定的API获取真实内存使用情况
    // 这里使用缓存大小作为简化指标
    return cacheSize * 0.1; // 假设每个缓存项占用0.1MB
  }

  /// 检查性能警告
  void _checkPerformanceWarnings(
    PerformanceMetric metric,
    void Function(List<String>) onCleanupCache,
  ) {
    final warnings = <String>[];

    if (metric.memoryUsageMB > 50) {
      warnings.add('内存使用过高: ${metric.memoryUsageMB.toStringAsFixed(1)}MB');
    }

    if (metric.cacheItemCount > 80) {
      warnings.add('缓存项过多: ${metric.cacheItemCount}');
      onCleanupCache(warnings);
    }

    if (metric.pendingTaskCount > 10) {
      warnings.add('待处理任务过多: ${metric.pendingTaskCount}');
    }

    if (warnings.isNotEmpty && kDebugMode) {
      log('⚠️ 性能警告: ${warnings.join(', ')}');
    }
  }

  /// 获取性能报告
  PerformanceReport getPerformanceReport({
    required int currentCacheSize,
    required int pendingTasks,
  }) {
    if (_metrics.isEmpty) {
      return PerformanceReport.empty();
    }

    final averageMemory =
        _metrics.map((m) => m.memoryUsageMB).reduce((a, b) => a + b) /
            _metrics.length;
    final maxMemory =
        _metrics.map((m) => m.memoryUsageMB).reduce((a, b) => a > b ? a : b);
    final averageCacheSize =
        _metrics.map((m) => m.cacheItemCount).reduce((a, b) => a + b) /
            _metrics.length;

    return PerformanceReport(
      averageMemoryUsage: averageMemory,
      maxMemoryUsage: maxMemory,
      averageCacheSize: averageCacheSize,
      totalMetrics: _metrics.length,
      currentCacheSize: currentCacheSize,
      pendingTasks: pendingTasks,
    );
  }

  /// 停止性能监控
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _isMonitoring = false;
  }

  /// 是否正在监控
  bool get isMonitoring => _isMonitoring;

  /// 获取所有监控指标
  List<PerformanceMetric> get metrics => List.unmodifiable(_metrics);
}
