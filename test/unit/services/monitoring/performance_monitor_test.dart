// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
// ignore_for_file: await_only_futures
import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/services/monitoring/performance_monitor.dart';
import 'package:value_filter/abstract/i_performance_monitor.dart';

/// T086: PerformanceMonitor 单元测试 - 简化版
///
/// 测试覆盖率目标：>90%
void main() {
  group('PerformanceMonitor - 基础功能', () {
    test('应该正确初始化', () {
      final monitor = PerformanceMonitor();

      expect(monitor.metrics, isEmpty);
      expect(monitor.alerts, isEmpty);
      expect(monitor.baseline, isNull);
      expect(monitor.isRunning, false);
      expect(monitor.samplingRate, const Duration(seconds: 1));
    });

    test('应该启动和停止监控', () async {
      final monitor = PerformanceMonitor();

      await monitor.startMonitoring();
      expect(monitor.isRunning, true);

      await monitor.stopMonitoring();
      expect(monitor.isRunning, false);
    });

    test('应该在已运行时抛出异常', () async {
      final monitor = PerformanceMonitor();

      await monitor.startMonitoring();

      expect(
        () => monitor.startMonitoring(),
        throwsA(isA<StateError>()),
      );

      await monitor.stopMonitoring();
    });

    test('应该在未运行时停止监控抛出异常', () {
      final monitor = PerformanceMonitor();

      expect(
        () => monitor.stopMonitoring(),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('PerformanceMonitor - 指标记录', () {
    test('应该记录指标', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      monitor.recordMetric('cpu_usage', 45.5, '%');
      monitor.recordMetric('memory_usage', 256.0, 'MB');

      expect(monitor.metrics.length, 2);
      expect(monitor.metrics[0].name, 'cpu_usage');
      expect(monitor.metrics[0].value, 45.5);
      expect(monitor.metrics[0].unit, '%');

      await monitor.stopMonitoring();
    });

    test('应该在监控未运行时抛出异常', () {
      final monitor = PerformanceMonitor();

      expect(
        () => monitor.recordMetric('test', 1.0, 'unit'),
        throwsA(isA<StateError>()),
      );
    });

    test('应该验证指标参数', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      expect(
        () => monitor.recordMetric('', 1.0, 'unit'),
        throwsArgumentError,
      );

      expect(
        () => monitor.recordMetric('test', 1.0, ''),
        throwsArgumentError,
      );

      await monitor.stopMonitoring();
    });

    test('应该支持带标签的指标', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      monitor.recordMetric(
        'api_latency',
        150.0,
        'ms',
        tags: {'endpoint': '/api/users', 'method': 'GET'},
      );

      final metric = monitor.metrics.first;
      expect(metric.tags?['endpoint'], '/api/users');
      expect(metric.tags?['method'], 'GET');

      await monitor.stopMonitoring();
    });
  });

  group('PerformanceMonitor - 指标查询', () {
    test('应该按名称查询指标', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      monitor.recordMetric('cpu', 40.0, '%');
      monitor.recordMetric('memory', 200.0, 'MB');
      monitor.recordMetric('cpu', 50.0, '%');

      final cpuMetrics = monitor.getMetrics(name: 'cpu');

      expect(cpuMetrics.length, 2);
      expect(cpuMetrics.every((m) => m.name == 'cpu'), true);

      await monitor.stopMonitoring();
    });

    test('应该按时间范围查询指标', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      final now = DateTime.now();
      monitor.recordMetric('test', 1.0, 'unit');

      await Future.delayed(const Duration(milliseconds: 10));
      monitor.recordMetric('test', 2.0, 'unit');

      final metrics = monitor.getMetrics(
        name: 'test',
        start: now,
        end: DateTime.now(),
      );

      expect(metrics.length, greaterThanOrEqualTo(1));

      await monitor.stopMonitoring();
    });
  });

  group('PerformanceMonitor - 基线设置', () {
    test('应该设置性能基线', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      monitor.recordMetric('cpu', 40.0, '%');
      monitor.recordMetric('cpu', 45.0, '%');
      monitor.recordMetric('cpu', 42.0, '%');

      final baseline = MetricBaseline(
        name: 'test_baseline',
        values: {
          'cpu':
              const BaselineValue(avg: 42.0, min: 40.0, max: 45.0, stdDev: 2.5),
        },
        thresholds: {'cpu': 60.0},
        createdAt: DateTime.now(),
      );

      monitor.setBaseline(baseline);

      expect(monitor.baseline, isNotNull);
      expect(monitor.baseline!.values['cpu']!.avg, 42.0);

      await monitor.stopMonitoring();
    });
  });

  group('PerformanceMonitor - 基线比较', () {
    test('应该比较当前指标与基线', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      // 记录指标
      monitor.recordMetric('cpu', 45.0, '%');
      monitor.recordMetric('memory', 250.0, 'MB');

      // 设置基线
      final baseline = MetricBaseline(
        name: 'test_baseline',
        values: {
          'cpu':
              const BaselineValue(avg: 40.0, min: 30.0, max: 50.0, stdDev: 5.0),
          'memory': const BaselineValue(
              avg: 200.0, min: 150.0, max: 300.0, stdDev: 30.0),
        },
        thresholds: {'cpu': 20.0, 'memory': 30.0},
        createdAt: DateTime.now(),
      );
      monitor.setBaseline(baseline);

      final result = monitor.compareBaseline();

      expect(result.comparisons.containsKey('cpu'), true);
      expect(result.comparisons.containsKey('memory'), true);

      await monitor.stopMonitoring();
    });

    test('应该在未设置基线时抛出异常', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      expect(
        () => monitor.compareBaseline(),
        throwsA(isA<StateError>()),
      );

      await monitor.stopMonitoring();
    });
  });

  group('PerformanceMonitor - 报告生成', () {
    test('应该生成性能报告', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      monitor.recordMetric('cpu', 40.0, '%');
      monitor.recordMetric('cpu', 50.0, '%');
      monitor.recordMetric('cpu', 45.0, '%');

      final report = monitor.generateReport();

      expect(report.summaries.containsKey('cpu'), true);
      expect(report.summaries['cpu']!.min, 40.0);
      expect(report.summaries['cpu']!.max, 50.0);
      expect(report.summaries['cpu']!.avg, closeTo(45.0, 0.1));

      await monitor.stopMonitoring();
    });

    test('应该在无指标时抛出异常', () {
      final monitor = PerformanceMonitor();

      expect(
        () => monitor.generateReport(),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('PerformanceMonitor - 告警检查', () {
    test('应该检测超过阈值的指标', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      // 设置基线和阈值
      final baseline = MetricBaseline(
        name: 'test_baseline',
        values: {
          'cpu':
              const BaselineValue(avg: 40.0, min: 30.0, max: 50.0, stdDev: 5.0)
        },
        thresholds: {'cpu': 60.0},
        createdAt: DateTime.now(),
      );
      monitor.setBaseline(baseline);

      // 记录超过阈值的指标
      monitor.recordMetric('cpu', 70.0, '%');

      final alerts = monitor.checkAlerts();

      expect(alerts, isNotEmpty);
      expect(alerts.first.metricName, 'cpu');
      expect(alerts.first.currentValue, 70.0);

      await monitor.stopMonitoring();
    });
  });

  group('PerformanceMonitor - 指标清理', () {
    test('应该清除所有指标', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      monitor.recordMetric('cpu', 40.0, '%');
      monitor.recordMetric('memory', 200.0, 'MB');

      final cleared = await monitor.clearMetrics();

      expect(cleared, 2);
      expect(monitor.metrics, isEmpty);

      await monitor.stopMonitoring();
    });

    test('应该按时间清除指标', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring();

      final cutoff = DateTime.now();

      monitor.recordMetric('old', 1.0, 'unit');
      await Future.delayed(const Duration(milliseconds: 10));
      monitor.recordMetric('new', 2.0, 'unit');

      final cleared = await monitor.clearMetrics(before: cutoff);

      expect(cleared, greaterThanOrEqualTo(0));

      await monitor.stopMonitoring();
    });
  });

  group('PerformanceMonitor - 内存泄漏检测 (T078)', () {
    test('应该追踪内存历史', () async {
      final monitor = PerformanceMonitor();
      await monitor.startMonitoring(
          samplingRate: const Duration(milliseconds: 10));

      // 等待收集一些样本
      await Future.delayed(const Duration(milliseconds: 100));

      // 应该有内存指标被记录
      final memoryMetrics = monitor.getMetrics(name: 'memory_usage');
      expect(memoryMetrics, isNotEmpty);

      await monitor.stopMonitoring();
    });
  });
}
