// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// 性能指标
class Metric {
  final String name;
  final double value;
  final DateTime timestamp;
  final String unit;
  final Map<String, dynamic>? tags;

  const Metric({
    required this.name,
    required this.value,
    required this.timestamp,
    required this.unit,
    this.tags,
  });
}

/// 性能基线
class MetricBaseline {
  final String name;
  final Map<String, BaselineValue> values;
  final DateTime createdAt;
  final Map<String, double> thresholds;
  final String? description;

  MetricBaseline({
    required this.name,
    required this.values,
    required this.createdAt,
    required this.thresholds,
    this.description,
  });

  BaselineValue getBaseline(String metricName) {
    return values[metricName]!;
  }
}

/// 基线值
class BaselineValue {
  final double min;
  final double max;
  final double avg;
  final double stdDev;

  const BaselineValue({
    required this.min,
    required this.max,
    required this.avg,
    required this.stdDev,
  });
}

/// 告警
class Alert {
  final String id;
  final String metricName;
  final AlertSeverity severity;
  final String message;
  final double currentValue;
  final double threshold;
  final DateTime triggeredAt;
  final AlertStatus status;
  final Map<String, dynamic>? context;

  Alert({
    required this.id,
    required this.metricName,
    required this.severity,
    required this.message,
    required this.currentValue,
    required this.threshold,
    required this.triggeredAt,
    required this.status,
    this.context,
  });

  Alert acknowledge() {
    return Alert(
      id: id,
      metricName: metricName,
      severity: severity,
      message: message,
      currentValue: currentValue,
      threshold: threshold,
      triggeredAt: triggeredAt,
      status: AlertStatus.acknowledged,
      context: context,
    );
  }

  Alert resolve() {
    return Alert(
      id: id,
      metricName: metricName,
      severity: severity,
      message: message,
      currentValue: currentValue,
      threshold: threshold,
      triggeredAt: triggeredAt,
      status: AlertStatus.resolved,
      context: context,
    );
  }
}

/// 告警严重程度
enum AlertSeverity {
  info,
  warning,
  error,
  critical,
}

/// 告警状态
enum AlertStatus {
  active,
  acknowledged,
  resolved,
}

/// 性能报告
class PerformanceReport {
  final DateTimeRange range;
  final Map<String, MetricSummary> summaries;
  final List<Alert> triggeredAlerts;
  final BaselineComparisonResult baselineComparison;
  final String? notes;

  const PerformanceReport({
    required this.range,
    required this.summaries,
    required this.triggeredAlerts,
    required this.baselineComparison,
    this.notes,
  });
}

/// 指标汇总
class MetricSummary {
  final String name;
  final double min;
  final double max;
  final double avg;
  final double median;
  final double stdDev;
  final int sampleCount;

  const MetricSummary({
    required this.name,
    required this.min,
    required this.max,
    required this.avg,
    required this.median,
    required this.stdDev,
    required this.sampleCount,
  });
}

/// 基线对比结果
class BaselineComparisonResult {
  final bool isWithinBaseline;
  final Map<String, MetricComparison> comparisons;
  final List<String> regressions;
  final List<String> improvements;

  const BaselineComparisonResult({
    required this.isWithinBaseline,
    required this.comparisons,
    required this.regressions,
    required this.improvements,
  });
}

/// 指标对比
class MetricComparison {
  final double current;
  final double baseline;
  final double deviation;
  final bool isWithinThreshold;
  final String? message;

  const MetricComparison({
    required this.current,
    required this.baseline,
    required this.deviation,
    required this.isWithinThreshold,
    this.message,
  });
}

/// 时间范围
class DateTimeRange {
  final DateTime start;
  final DateTime end;

  const DateTimeRange({required this.start, required this.end});
}

/// 性能监控接口
abstract class IPerformanceMonitor {
  /// 获取指标列表
  List<Metric> get metrics;

  /// 获取性能基线
  MetricBaseline? get baseline;

  /// 获取告警列表
  List<Alert> get alerts;

  /// 获取采样率
  Duration get samplingRate;

  /// 获取监控运行状态
  bool get isRunning;

  /// 开始监控
  ///
  /// 参数 [samplingRate] 采样间隔, 默认1秒
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [StateError] 如果监控已在运行
  Future<void> startMonitoring({Duration? samplingRate});

  /// 停止监控
  ///
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [StateError] 如果监控未运行
  Future<void> stopMonitoring();

  /// 记录指标
  ///
  /// 参数 [name] 指标名称, 不能为空
  /// 参数 [value] 指标值
  /// 参数 [unit] 单位, 不能为空
  /// 参数 [tags] 标签, 可选
  /// 抛出 [ArgumentError] 如果name或unit为空
  /// 抛出 [StateError] 如果监控未运行
  void recordMetric(String name, double value, String unit,
      {Map<String, dynamic>? tags});

  /// 获取指标列表
  ///
  /// 参数 [name] 指标名称, 可选
  /// 参数 [start] 开始时间, 可选
  /// 参数 [end] 结束时间, 可选
  /// 返回 [List<Metric>] 指标列表
  List<Metric> getMetrics({String? name, DateTime? start, DateTime? end});

  /// 设置性能基线
  ///
  /// 参数 [baseline] 性能基线, 不能为null
  /// 抛出 [ArgumentError] 如果baseline为null
  void setBaseline(MetricBaseline baseline);

  /// 对比基线
  ///
  /// 返回 [BaselineComparisonResult] 对比结果
  /// 抛出 [StateError] 如果未设置基线
  BaselineComparisonResult compareBaseline();

  /// 生成性能报告
  ///
  /// 参数 [range] 时间范围, 可选
  /// 返回 [PerformanceReport] 性能报告
  /// 抛出 [StateError] 如果没有指标数据
  PerformanceReport generateReport({DateTimeRange? range});

  /// 检查告警
  ///
  /// 返回 [List<Alert>] 新触发的告警列表
  List<Alert> checkAlerts();

  /// 清除指标
  ///
  /// 参数 [before] 清除指定时间之前的指标, 可选
  /// 返回 [int] 清除的指标数量
  int clearMetrics({DateTime? before});
}
