// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:math' show sqrt;
import '../../abstract/i_performance_monitor.dart';

/// 指标计算器
///
/// 提供指标统计计算和基线对比功能
class MetricCalculator {
  /// 计算指标汇总信息
  ///
  /// [metrics] 指标列表
  /// 返回 MetricSummary 对象
  static MetricSummary calculateMetricSummary(List<Metric> metrics) {
    if (metrics.isEmpty) {
      throw ArgumentError('METRICS_EMPTY: 指标列表不能为空');
    }

    final values = metrics.map((m) => m.value).toList();

    values.sort();
    final min = values.first;
    final max = values.last;
    final avg = values.reduce((a, b) => a + b) / values.length;
    final median = values.length % 2 == 0
        ? (values[values.length ~/ 2] + values[values.length ~/ 2 - 1]) / 2
        : values[values.length ~/ 2];

    final variance =
        values.map((v) => (v - avg) * (v - avg)).reduce((a, b) => a + b) /
            values.length;
    final stdDev = variance > 0 ? sqrt(variance) : 0.0;

    return MetricSummary(
      name: metrics.first.name,
      min: min,
      max: max,
      avg: avg,
      median: median,
      stdDev: stdDev,
      sampleCount: values.length,
    );
  }

  /// 计算指标汇总信息（批量）
  ///
  /// [metrics] 指标列表
  /// 返回按指标名称分组的 MetricSummary 映射
  static Map<String, MetricSummary> calculateSummaries(List<Metric> metrics) {
    final metricNames = metrics.map((m) => m.name).toSet();
    final summaries = <String, MetricSummary>{};

    for (final name in metricNames) {
      final nameMetrics = metrics.where((m) => m.name == name).toList();
      summaries[name] = calculateMetricSummary(nameMetrics);
    }

    return summaries;
  }

  /// 对比基线
  ///
  /// [metrics] 当前指标列表
  /// [baseline] 基线数据
  /// [getMetricsByName] 按名称获取指标的函数
  /// 返回 BaselineComparisonResult 对象
  static BaselineComparisonResult compareBaseline(
    List<Metric> metrics,
    MetricBaseline baseline,
    List<Metric> Function(String name) getMetricsByName,
  ) {
    final comparisons = <String, MetricComparison>{};
    final regressions = <String>[];
    final improvements = <String>[];

    for (final metricName in baseline.values.keys) {
      final baselineValue = baseline.values[metricName]!;
      final currentMetrics = getMetricsByName(metricName);

      if (currentMetrics.isEmpty) continue;

      final currentValue =
          currentMetrics.map((m) => m.value).reduce((a, b) => a + b) /
              currentMetrics.length;
      final deviation =
          ((currentValue - baselineValue.avg) / baselineValue.avg * 100).abs();
      final threshold = baseline.thresholds[metricName] ?? 10.0;
      final isWithinThreshold = deviation <= threshold;

      comparisons[metricName] = MetricComparison(
        current: currentValue,
        baseline: baselineValue.avg,
        deviation: deviation,
        isWithinThreshold: isWithinThreshold,
        message: isWithinThreshold
            ? 'Within baseline'
            : 'Deviation ${deviation.toStringAsFixed(2)}% exceeds threshold ${threshold.toStringAsFixed(1)}%',
      );

      if (currentValue > baselineValue.avg) {
        regressions.add(metricName);
      } else if (currentValue < baselineValue.avg) {
        improvements.add(metricName);
      }
    }

    final isWithinBaseline = regressions.isEmpty;

    return BaselineComparisonResult(
      isWithinBaseline: isWithinBaseline,
      comparisons: comparisons,
      regressions: regressions,
      improvements: improvements,
    );
  }
}
