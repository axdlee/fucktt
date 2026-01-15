// ignore_for_file: prefer_relative_imports
import 'package:value_filter/abstract/i_performance_monitor.dart';

/// APM服务
///
/// 提供性能监控和指标展示
class APMService {
  final IPerformanceMonitor _monitor;

  APMService(this._monitor);

  /// 启动APM监控
  Future<void> start({Duration? samplingRate}) async {
    await _monitor.startMonitoring(samplingRate: samplingRate);
  }

  /// 停止APM监控
  Future<void> stop() async {
    await _monitor.stopMonitoring();
  }

  /// 记录自定义指标
  void recordMetric(String name, double value, String unit,
      {Map<String, dynamic>? tags}) {
    _monitor.recordMetric(name, value, unit, tags: tags);
  }

  /// 获取所有指标
  List<Metric> getMetrics({String? name, DateTime? start, DateTime? end}) {
    return _monitor.getMetrics(name: name, start: start, end: end);
  }

  /// 检查告警
  List<Alert> checkAlerts() {
    return _monitor.checkAlerts();
  }

  /// 生成报告
  PerformanceReport generateReport({DateTimeRange? range}) {
    return _monitor.generateReport(range: range);
  }
}
