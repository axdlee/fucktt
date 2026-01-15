// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer' as developer;
import '../../abstract/i_performance_monitor.dart';

/// 内存泄漏检测器
class MemoryLeakDetector {
  final Function(String, double, String) _recordMetric;
  final Function(Alert) _addAlert;

  final List<double> _memoryHistory = [];
  static const _memoryHistoryMaxLength = 60; // 保留60个采样点
  static const _memoryGrowthThreshold = 1.5; // 增长50%触发警告

  MemoryLeakDetector({
    required Function(String, double, String) recordMetric,
    required Function(Alert) addAlert,
  })  : _recordMetric = recordMetric,
        _addAlert = addAlert;

  /// 收集内存指标
  void collectMetrics() {
    try {
      // 获取当前内存使用情况（简化实现，实际应使用Platform-specific API）
      final currentMemory = _estimateMemoryUsage();

      // 记录内存历史
      _memoryHistory.add(currentMemory);
      if (_memoryHistory.length > _memoryHistoryMaxLength) {
        _memoryHistory.removeAt(0);
      }

      // 检测内存泄漏
      if (_memoryHistory.length >= 30) {
        // 至少30个采样点才检测
        _detectMemoryLeak();
      }

      // 记录内存指标
      _recordMetric(
        'memory_usage',
        currentMemory,
        'MB',
      );
    } catch (e) {
      developer.log('收集性能指标失败: $e', name: 'MemoryLeakDetector');
    }
  }

  /// 估算内存使用（简化实现）
  double _estimateMemoryUsage() {
    // 实际应使用 dart:developer 的 getCurrentRSS() 或 Platform-specific API
    // 这里使用指标数量作为简化估算
    return (_memoryHistory.length * 0.001) + (_memoryHistory.length * 0.0005);
  }

  /// 检测内存泄漏
  void _detectMemoryLeak() {
    if (_memoryHistory.length < 30) return;

    // 计算最近30秒的平均内存
    final recentAvg = _memoryHistory
            .skip(_memoryHistory.length - 30)
            .reduce((a, b) => a + b) /
        30;

    // 计算早期30秒的平均内存
    final earlyAvg = _memoryHistory.take(30).reduce((a, b) => a + b) / 30;

    // 检测内存增长
    if (earlyAvg > 0 && recentAvg / earlyAvg > _memoryGrowthThreshold) {
      final alert = Alert(
        id: 'memory_leak_${DateTime.now().millisecondsSinceEpoch}',
        metricName: 'memory_usage',
        message:
            '检测到潜在内存泄漏: 内存从 ${earlyAvg.toStringAsFixed(2)}MB 增长到 ${recentAvg.toStringAsFixed(2)}MB',
        threshold: earlyAvg * _memoryGrowthThreshold,
        currentValue: recentAvg,
        severity: AlertSeverity.warning,
        triggeredAt: DateTime.now(),
        status: AlertStatus.active,
        context: {'type': 'memory_leak'},
      );

      _addAlert(alert);

      developer.log(
        '⚠️ ${alert.message}',
        name: 'MemoryLeakDetector',
        level: 900,
      );
    }
  }
}
