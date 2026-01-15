// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads

import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';

import 'performance_models.dart';
import 'performance_cache.dart';
import 'performance_monitor.dart';
import 'performance_tasks.dart';
import 'performance_utils.dart';

/// 性能优化服务 - 提升应用性能和响应速度
class PerformanceService {
  static final PerformanceService _instance = PerformanceService._internal();
  factory PerformanceService() => _instance;
  PerformanceService._internal();

  /// 缓存管理器
  final PerformanceCacheManager _cacheManager = PerformanceCacheManager();

  /// 性能监控器
  final PerformanceMonitor _monitor = PerformanceMonitor();

  /// 任务管理器
  final PerformanceTaskManager _taskManager = PerformanceTaskManager();

  /// 工具管理器
  final PerformanceUtils _utils = PerformanceUtils();

  /// 内存清理定时器
  Timer? _cleanupTimer;

  /// 测试环境标志
  bool _isTestEnvironment = false;

  /// 设置测试环境
  void setTestEnvironment(bool isTest) {
    _isTestEnvironment = isTest;
  }

  /// 初始化性能服务
  Future<void> initialize() async {
    await _monitor.setupPerformanceMonitoring(
      cacheSize: _cacheManager.cacheSize,
      pendingTaskCount: _taskManager.pendingTaskCount,
      onCleanupCache: (warnings) => _cacheManager.cleanupCache(),
    );

    await _utils.optimizeSystemSettings();

    // 仅在非测试环境中启动定时器
    if (!_isTestEnvironment) {
      _startMemoryCleaner();
    }
  }

  /// 启动内存清理器
  void _startMemoryCleaner() {
    _cleanupTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _cacheManager.cleanupCache();
      _taskManager.cleanupPendingTasks();
    });
  }

  /// 缓存数据
  void cacheData<T>(String key, T data, {Duration? duration}) {
    _cacheManager.cacheData(key, data, duration: duration);
  }

  /// 获取缓存数据
  T? getCachedData<T>(String key) {
    return _cacheManager.getCachedData<T>(key);
  }

  /// 清理缓存
  void cleanupCache() {
    _cacheManager.cleanupCache();
  }

  /// 清理所有缓存
  void clearAllCache() {
    _cacheManager.clearAll();
  }

  /// 预加载数据
  Future<void> preloadData() async {
    await _utils.preloadData(_cacheManager);
  }

  /// 添加异步任务
  void addTask(Future task) {
    _taskManager.addTask(task);
  }

  /// 清理待处理任务
  void cleanupPendingTasks() {
    _taskManager.cleanupPendingTasks();
  }

  /// 在隔离线程中运行任务
  static Future<R> runInIsolate<T, R>(
    ComputeCallback<T, R> callback,
    T message,
  ) {
    return PerformanceTaskManager.runInIsolate(callback, message);
  }

  /// 批量处理任务
  static Future<List<R>> batchProcess<T, R>(
    List<T> items,
    Future<R> Function(T) processor, {
    int batchSize = 10,
  }) {
    return PerformanceTaskManager.batchProcess(items, processor,
        batchSize: batchSize);
  }

  /// 获取性能报告
  PerformanceReport getPerformanceReport() {
    return _monitor.getPerformanceReport(
      currentCacheSize: _cacheManager.cacheSize,
      pendingTasks: _taskManager.pendingTaskCount,
    );
  }

  /// 获取所有性能指标
  List<PerformanceMetric> get metrics => _monitor.metrics;

  /// 是否正在监控
  bool get isMonitoring => _monitor.isMonitoring;

  /// 停止性能监控
  void dispose() {
    _monitor.stopMonitoring();
    _cleanupTimer?.cancel();
    clearAllCache();
    _taskManager.clearAllTasks();

    if (kDebugMode) {
      log('🔌 性能服务已释放');
    }
  }
}
