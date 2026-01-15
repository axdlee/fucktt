// ignore_for_file: prefer_relative_imports
import 'package:value_filter/abstract/i_performance_monitor.dart';
import 'dart:async';

import 'memory_leak_detector.dart';
import 'metric_calculator.dart';

/// 性能监控器
///
/// 提供性能指标追踪和告警功能
class PerformanceMonitor implements IPerformanceMonitor {
  final _metrics = <Metric>[];
  final _alerts = <Alert>[];
  MetricBaseline? _baseline;
  Duration _samplingRate = const Duration(seconds: 1);
  Timer? _timer;
  bool _isRunning = false;

  /// 内存泄漏检测器
  late final MemoryLeakDetector _memoryLeakDetector;

  PerformanceMonitor() {
    _memoryLeakDetector = MemoryLeakDetector(
      recordMetric: _recordMetricInternal,
      addAlert: _addAlertInternal,
    );
  }

  /// 内部记录指标方法
  void _recordMetricInternal(String name, double value, String unit) {
    _metrics.add(Metric(
      name: name,
      value: value,
      timestamp: DateTime.now(),
      unit: unit,
    ));
  }

  /// 内部添加告警方法
  void _addAlertInternal(Alert alert) {
    _alerts.add(alert);
  }

  @override
  List<Metric> get metrics => List.unmodifiable(_metrics);

  @override
  MetricBaseline? get baseline => _baseline;

  @override
  List<Alert> get alerts => List.unmodifiable(_alerts);

  @override
  Duration get samplingRate => _samplingRate;

  @override
  bool get isRunning => _isRunning;

  @override
  Future<void> startMonitoring({Duration? samplingRate}) async {
    if (_isRunning) {
      throw StateError(
          'PERF_MONITOR_ALREADY_RUNNING: Performance monitor is already running');
    }

    if (samplingRate != null) {
      _samplingRate = samplingRate;
    }

    _isRunning = true;
    _timer = Timer.periodic(_samplingRate, (_) {
      _collectMetrics();
    });
  }

  @override
  Future<void> stopMonitoring() async {
    if (!_isRunning) {
      throw StateError(
          'PERF_MONITOR_NOT_RUNNING: Performance monitor is not running');
    }

    _isRunning = false;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void recordMetric(String name, double value, String unit,
      {Map<String, dynamic>? tags}) {
    if (name.isEmpty || unit.isEmpty) {
      throw ArgumentError(
          'PERF_INVALID_METRIC: Metric name or unit cannot be null');
    }

    if (!_isRunning) {
      throw StateError(
          'PERF_MONITOR_NOT_RUNNING: Performance monitor is not running');
    }

    final metric = Metric(
      name: name,
      value: value,
      timestamp: DateTime.now(),
      unit: unit,
      tags: tags,
    );

    _metrics.add(metric);
  }

  @override
  List<Metric> getMetrics({String? name, DateTime? start, DateTime? end}) {
    return _metrics.where((metric) {
      if (name != null && metric.name != name) {
        return false;
      }
      if (start != null && metric.timestamp.isBefore(start)) {
        return false;
      }
      if (end != null && metric.timestamp.isAfter(end)) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  void setBaseline(MetricBaseline baseline) {
    _baseline = baseline;
  }

  @override
  BaselineComparisonResult compareBaseline() {
    if (_baseline == null) {
      throw StateError('PERF_NO_BASELINE: No baseline has been set');
    }

    return MetricCalculator.compareBaseline(
      _metrics,
      _baseline!,
      (name) => getMetrics(name: name),
    );
  }

  @override
  PerformanceReport generateReport({DateTimeRange? range}) {
    if (_metrics.isEmpty) {
      throw StateError('PERF_NO_METRICS: No metrics available');
    }

    final filteredMetrics = range != null
        ? _metrics
            .where((m) =>
                m.timestamp.isAfter(range.start) &&
                m.timestamp.isBefore(range.end))
            .toList()
        : List<Metric>.from(_metrics);

    final summaries = MetricCalculator.calculateSummaries(filteredMetrics);

    final baselineComparison = _baseline != null
        ? compareBaseline()
        : const BaselineComparisonResult(
            isWithinBaseline: true,
            comparisons: {},
            regressions: [],
            improvements: [],
          );

    return PerformanceReport(
      range: range ??
          DateTimeRange(
            start: filteredMetrics.first.timestamp,
            end: filteredMetrics.last.timestamp,
          ),
      summaries: summaries,
      triggeredAlerts:
          _alerts.where((a) => a.status == AlertStatus.active).toList(),
      baselineComparison: baselineComparison,
    );
  }

  @override
  List<Alert> checkAlerts() {
    final newAlerts = <Alert>[];

    if (_baseline != null) {
      for (final metricName in _baseline!.thresholds.keys) {
        final threshold = _baseline!.thresholds[metricName]!;
        final currentMetrics = getMetrics(name: metricName);

        if (currentMetrics.isEmpty) continue;

        final currentValue = currentMetrics.last.value;

        if (currentValue > threshold) {
          final alertId =
              '${metricName}_${DateTime.now().millisecondsSinceEpoch}';

          if (!_alerts.any((a) => a.id == alertId)) {
            final alert = Alert(
              id: alertId,
              metricName: metricName,
              severity: _getSeverity(currentValue, threshold),
              message:
                  '$metricName ($currentValue) exceeds threshold ($threshold)',
              currentValue: currentValue,
              threshold: threshold,
              triggeredAt: DateTime.now(),
              status: AlertStatus.active,
            );

            _alerts.add(alert);
            newAlerts.add(alert);
          }
        }
      }
    }

    return newAlerts;
  }

  @override
  int clearMetrics({DateTime? before}) {
    if (before != null) {
      final count = _metrics.where((m) => m.timestamp.isBefore(before)).length;
      _metrics.removeWhere((m) => m.timestamp.isBefore(before));
      return count;
    }

    final count = _metrics.length;
    _metrics.clear();
    return count;
  }

  /// 收集性能指标（包含内存泄漏检测）
  void _collectMetrics() {
    _memoryLeakDetector.collectMetrics();
  }

  AlertSeverity _getSeverity(double value, double threshold) {
    final ratio = value / threshold;
    if (ratio > 2.0) return AlertSeverity.critical;
    if (ratio > 1.5) return AlertSeverity.error;
    if (ratio > 1.2) return AlertSeverity.warning;
    return AlertSeverity.info;
  }
}
