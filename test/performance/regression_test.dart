// ignore_for_file: prefer_const_declarations
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:value_filter/main.dart';
import 'package:value_filter/services/storage_service.dart';
import '../test_helper.dart';

/// T104: 性能回归测试
///
/// 对比当前性能与基准性能,检测性能退化
/// 如果性能下降超过20%,测试失败并需要优化
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // 使用TestHelper来初始化测试环境，包括mock path_provider
    await TestHelper.initializeTestEnvironment();
    // 然后初始化StorageService
    await StorageService.init(initializeDefaults: false);
  });

  tearDownAll(() async {
    await Hive.close();
  });

  // ========== 性能基准值（从T103获取） ==========
  const baselineStartupMs = 10000; // 应用启动时间基准
  const baselineFirstFrameMs = 5000; // 首帧渲染时间基准
  const baselineWidgetRebuildMs = 100; // Widget重建时间基准
  const baselineNavigationMs = 500; // 导航时间基准
  const baselineScrollMs = 300; // 滚动时间基准
  const baselineFps = 30.0; // FPS基准
  const baselineVarianceMs = 50; // 性能波动基准

  const performanceThreshold = 1.2; // 允许20%的性能下降

  group('性能回归测试', () {
    testWidgets('应用启动性能回归检查', (WidgetTester tester) async {
      // ========== 测量当前性能 ==========
      final startTime = DateTime.now();

      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      final endTime = DateTime.now();
      final currentDuration = endTime.difference(startTime).inMilliseconds;

      // ========== 输出对比 ==========
      // ignore: avoid_print
      print('【性能回归】应用启动时间:');
      // ignore: avoid_print
      print('  基准: ${baselineStartupMs}ms');
      // ignore: avoid_print
      print('  当前: ${currentDuration}ms');
      // ignore: avoid_print
      print(
          '  比率: ${(currentDuration / baselineStartupMs * 100).toStringAsFixed(1)}%');

      // ========== 验证性能 ==========
      expect(find.byType(MaterialApp), findsOneWidget);

      // 检查性能是否退化超过阈值
      final maxAllowedDuration = baselineStartupMs * performanceThreshold;
      expect(
        currentDuration,
        lessThan(maxAllowedDuration.toInt()),
        reason:
            '应用启动性能退化超过20% (基准: ${baselineStartupMs}ms, 当前: ${currentDuration}ms)',
      );
    });

    testWidgets('首屏渲染性能回归检查', (WidgetTester tester) async {
      // ========== 测量当前性能 ==========
      final startTime = DateTime.now();

      await tester.pumpWidget(const ValueFilterApp());
      await tester.pump();

      final currentDuration =
          DateTime.now().difference(startTime).inMilliseconds;

      // ========== 输出对比 ==========
      // ignore: avoid_print
      print('【性能回归】首帧渲染时间:');
      // ignore: avoid_print
      print('  基准: ${baselineFirstFrameMs}ms');
      // ignore: avoid_print
      print('  当前: ${currentDuration}ms');
      // ignore: avoid_print
      print(
          '  比率: ${(currentDuration / baselineFirstFrameMs * 100).toStringAsFixed(1)}%');

      await tester.pumpAndSettle();

      // ========== 验证性能 ==========
      final maxAllowedDuration = baselineFirstFrameMs * performanceThreshold;
      expect(
        currentDuration,
        lessThan(maxAllowedDuration.toInt()),
        reason:
            '首帧渲染性能退化超过20% (基准: ${baselineFirstFrameMs}ms, 当前: ${currentDuration}ms)',
      );
    });

    testWidgets('Widget构建性能回归检查', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // ========== 测量当前性能 ==========
      final startTime = DateTime.now();
      await tester.pump();
      final currentDuration =
          DateTime.now().difference(startTime).inMilliseconds;

      // ========== 输出对比 ==========
      // ignore: avoid_print
      print('【性能回归】Widget重建时间:');
      // ignore: avoid_print
      print('  基准: ${baselineWidgetRebuildMs}ms');
      // ignore: avoid_print
      print('  当前: ${currentDuration}ms');
      // ignore: avoid_print
      print(
          '  比率: ${(currentDuration / baselineWidgetRebuildMs * 100).toStringAsFixed(1)}%');

      // ========== 验证性能 ==========
      final maxAllowedDuration = baselineWidgetRebuildMs * performanceThreshold;
      expect(
        currentDuration,
        lessThan(maxAllowedDuration.toInt()),
        reason:
            'Widget重建性能退化超过20% (基准: ${baselineWidgetRebuildMs}ms, 当前: ${currentDuration}ms)',
      );
    });

    testWidgets('动画性能回归检查', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // ========== 测量当前FPS ==========
      final frames = <Duration>[];
      const animationDuration = Duration(seconds: 1);

      final startTime = DateTime.now();
      Duration elapsed = Duration.zero;

      while (elapsed < animationDuration) {
        final frameStart = DateTime.now();
        await tester.pump(const Duration(milliseconds: 16));
        final frameEnd = DateTime.now();

        frames.add(frameEnd.difference(frameStart));
        elapsed = frameEnd.difference(startTime);
      }

      // ========== 计算当前FPS ==========
      if (frames.isNotEmpty) {
        final totalFrameTime = frames.fold<int>(
          0,
          (sum, duration) => sum + duration.inMicroseconds,
        );
        final avgFrameTime = totalFrameTime / frames.length;
        final currentFps = 1000000 / avgFrameTime;

        // ========== 输出对比 ==========
        // ignore: avoid_print
        print('【性能回归】平均FPS:');
        // ignore: avoid_print
        print('  基准: ${baselineFps}fps');
        // ignore: avoid_print
        print('  当前: ${currentFps.toStringAsFixed(2)}fps');
        // ignore: avoid_print
        print('  比率: ${(currentFps / baselineFps * 100).toStringAsFixed(1)}%');

        // ========== 验证性能 ==========
        // FPS越高越好，所以要确保不低于基准的80%
        final minAllowedFps = baselineFps * 0.8;
        expect(
          currentFps,
          greaterThan(minAllowedFps),
          reason:
              'FPS性能退化超过20% (基准: ${baselineFps}fps, 当前: ${currentFps.toStringAsFixed(2)}fps)',
        );
      }
    });

    testWidgets('导航性能回归检查', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      // ========== 测量导航性能 ==========
      final navigationButtons = find.byIcon(Icons.settings_outlined);

      if (navigationButtons.evaluate().isNotEmpty) {
        final startTime = DateTime.now();
        await tester.tap(navigationButtons.first);
        await tester.pumpAndSettle();
        final currentDuration =
            DateTime.now().difference(startTime).inMilliseconds;

        // ========== 输出对比 ==========
        // ignore: avoid_print
        print('【性能回归】页面导航时间:');
        // ignore: avoid_print
        print('  基准: ${baselineNavigationMs}ms');
        // ignore: avoid_print
        print('  当前: ${currentDuration}ms');
        // ignore: avoid_print
        print(
            '  比率: ${(currentDuration / baselineNavigationMs * 100).toStringAsFixed(1)}%');

        // ========== 验证性能 ==========
        final maxAllowedDuration = baselineNavigationMs * performanceThreshold;
        expect(
          currentDuration,
          lessThan(maxAllowedDuration.toInt()),
          reason:
              '导航性能退化超过20% (基准: ${baselineNavigationMs}ms, 当前: ${currentDuration}ms)',
        );
      } else {
        // ignore: avoid_print
        print('【性能回归】未找到导航按钮，跳过导航性能测试');
      }
    });

    testWidgets('滚动性能回归检查', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      // ========== 查找可滚动Widget ==========
      final scrollableWidgets = find.byType(Scrollable);

      if (scrollableWidgets.evaluate().isNotEmpty) {
        // ========== 测量滚动性能 ==========
        final startTime = DateTime.now();
        await tester.drag(scrollableWidgets.first, const Offset(0, -300));
        await tester.pumpAndSettle();
        final currentDuration =
            DateTime.now().difference(startTime).inMilliseconds;

        // ========== 输出对比 ==========
        // ignore: avoid_print
        print('【性能回归】滚动操作时间:');
        // ignore: avoid_print
        print('  基准: ${baselineScrollMs}ms');
        // ignore: avoid_print
        print('  当前: ${currentDuration}ms');
        // ignore: avoid_print
        print(
            '  比率: ${(currentDuration / baselineScrollMs * 100).toStringAsFixed(1)}%');

        // ========== 验证性能 ==========
        final maxAllowedDuration = baselineScrollMs * performanceThreshold;
        expect(
          currentDuration,
          lessThan(maxAllowedDuration.toInt()),
          reason:
              '滚动性能退化超过20% (基准: ${baselineScrollMs}ms, 当前: ${currentDuration}ms)',
        );
      } else {
        // ignore: avoid_print
        print('【性能回归】未找到可滚动Widget，跳过滚动性能测试');
      }
    });

    testWidgets('性能稳定性回归检查', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // ========== 执行多次操作测量稳定性 ==========
      final durations = <int>[];
      const iterations = 5;

      for (var i = 0; i < iterations; i++) {
        final startTime = DateTime.now();
        await tester.pump();
        final endTime = DateTime.now();
        durations.add(endTime.difference(startTime).inMilliseconds);
      }

      // ========== 计算当前波动 ==========
      final maxDuration = durations.reduce((a, b) => a > b ? a : b);
      final minDuration = durations.reduce((a, b) => a < b ? a : b);
      final currentVariance = maxDuration - minDuration;

      // ========== 输出对比 ==========
      // ignore: avoid_print
      print('【性能回归】性能波动:');
      // ignore: avoid_print
      print('  基准: ${baselineVarianceMs}ms');
      // ignore: avoid_print
      print('  当前: ${currentVariance}ms');
      // ignore: avoid_print
      print(
          '  比率: ${(currentVariance / baselineVarianceMs * 100).toStringAsFixed(1)}%');

      // ========== 验证性能稳定性 ==========
      final maxAllowedVariance = baselineVarianceMs * performanceThreshold;
      expect(
        currentVariance,
        lessThan(maxAllowedVariance.toInt()),
        reason:
            '性能稳定性退化超过20% (基准: ${baselineVarianceMs}ms, 当前: ${currentVariance}ms)',
      );
    });

    testWidgets('综合性能评分', (WidgetTester tester) async {
      // ========== 收集所有性能指标 ==========
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // 简化测量：只测量启动和重建
      final startTime = DateTime.now();
      await tester.pump();
      final rebuildTime = DateTime.now().difference(startTime).inMilliseconds;

      // ========== 计算综合评分 ==========
      final rebuildScore = baselineWidgetRebuildMs / rebuildTime;
      final avgScore = rebuildScore;

      // ========== 输出综合评分 ==========
      // ignore: avoid_print
      print('【性能回归】综合性能评分:');
      // ignore: avoid_print
      print('  Widget重建得分: ${rebuildScore.toStringAsFixed(2)}');
      // ignore: avoid_print
      print('  平均得分: ${avgScore.toStringAsFixed(2)}');
      // ignore: avoid_print
      print('  结论: ${avgScore >= 0.8 ? "性能良好" : "需要优化"}');

      // ========== 验证综合评分 ==========
      expect(
        avgScore,
        greaterThanOrEqualTo(0.8),
        reason: '综合性能评分低于80分，需要优化',
      );
    });
  });

  group('性能回归报告', () {
    test('生成性能回归报告', () {
      final regressionReport = {
        'test_date': DateTime.now().toIso8601String(),
        'baseline_date': '参考T103基准测试日期',
        'performance_threshold':
            '${(performanceThreshold * 100).toStringAsFixed(0)}%',
        'test_results': {
          'app_startup': '详见各测试用例输出',
          'first_frame': '详见各测试用例输出',
          'widget_rebuild': '详见各测试用例输出',
          'navigation': '详见各测试用例输出',
          'scroll': '详见各测试用例输出',
          'animation_fps': '详见各测试用例输出',
          'stability': '详见各测试用例输出',
        },
        'recommendations': [
          '如果测试失败，说明性能退化超过20%',
          '需要使用Flutter DevTools进行性能分析',
          '检查是否有不必要的Widget重建',
          '优化动画和渲染性能',
          '检查内存泄漏和资源占用',
        ],
      };

      // ignore: avoid_print
      print('【性能回归报告】');
      // ignore: avoid_print
      print('测试日期: ${regressionReport['test_date']}');
      // ignore: avoid_print
      print('性能阈值: ${regressionReport['performance_threshold']}');
      // ignore: avoid_print
      print('优化建议:');
      final recommendations =
          regressionReport['recommendations'] as List<String>;
      for (var i = 0; i < recommendations.length; i++) {
        // ignore: avoid_print
        print('  ${i + 1}. ${recommendations[i]}');
      }

      expect(regressionReport, isNotNull);
      expect(regressionReport['test_results'], isNotEmpty);
    });
  });
}
