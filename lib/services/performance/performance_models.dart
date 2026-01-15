// ignore_for_file: prefer_const_declarations, prefer_const_constructors, prefer_final_locals, prefer_final_fields, curly_braces_in_flow_control_structures, unawaited_futures, use_build_context_synchronously, sort_child_properties_last, unnecessary_brace_in_string_interps, valid_regexps, prefer_single_quotes, dangling_library_doc_comments, unnecessary_library_name, prefer_null_aware_operators, depend_on_referenced_packages, avoid_print
/// 性能服务数据模型
library performance_models;

/// 性能指标模型
class PerformanceMetric {
  final DateTime timestamp;
  final double memoryUsageMB;
  final int cacheItemCount;
  final int pendingTaskCount;

  PerformanceMetric({
    required this.timestamp,
    required this.memoryUsageMB,
    required this.cacheItemCount,
    required this.pendingTaskCount,
  });
}

/// 缓存项模型
class CacheItem {
  final dynamic data;
  final DateTime createdAt;
  final Duration duration;

  CacheItem({
    required this.data,
    required this.createdAt,
    required this.duration,
  });
}

/// 性能报告模型
class PerformanceReport {
  final double averageMemoryUsage;
  final double maxMemoryUsage;
  final double averageCacheSize;
  final int totalMetrics;
  final int currentCacheSize;
  final int pendingTasks;

  PerformanceReport({
    required this.averageMemoryUsage,
    required this.maxMemoryUsage,
    required this.averageCacheSize,
    required this.totalMetrics,
    required this.currentCacheSize,
    required this.pendingTasks,
  });

  factory PerformanceReport.empty() {
    return PerformanceReport(
      averageMemoryUsage: 0,
      maxMemoryUsage: 0,
      averageCacheSize: 0,
      totalMetrics: 0,
      currentCacheSize: 0,
      pendingTasks: 0,
    );
  }

  @override
  String toString() {
    return '''
性能报告:
- 平均内存使用: ${averageMemoryUsage.toStringAsFixed(2)}MB
- 峰值内存使用: ${maxMemoryUsage.toStringAsFixed(2)}MB
- 平均缓存大小: ${averageCacheSize.toStringAsFixed(1)}
- 当前缓存大小: $currentCacheSize
- 待处理任务: $pendingTasks
- 总监控次数: $totalMetrics
''';
  }
}
