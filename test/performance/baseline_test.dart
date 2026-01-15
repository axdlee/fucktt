// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
// ignore_for_file: duplicate_ignore
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/main.dart';
import 'package:value_filter/services/storage_service.dart';
import '../test_helper.dart';

/// T103: 性能基准测试
///
/// 建立应用性能基准指标,用于后续性能回归测试的对比
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // 使用TestHelper来初始化测试环境，包括mock path_provider
    await TestHelper.initializeTestEnvironment();
    // 然后初始化StorageService
    await StorageService.init(initializeDefaults: false);
  });

  tearDownAll(() async {
    await TestHelper.cleanupTestEnvironmentFull();
  });

  group('性能基准测试', () {
    testWidgets('应用启动性能基准', (WidgetTester tester) async {
      // ========== 测量应用启动时间 ==========
      final startTime = DateTime.now();

      await tester.pumpWidget(const ValueFilterApp());
      // 只pump首帧，不等待所有异步操作完成
      await tester.pump();

      final endTime = DateTime.now();
      final duration = endTime.difference(startTime);

      // ========== 输出性能指标 ==========
      // ignore: avoid_print
      print('【性能基准】应用启动时间: ${duration.inMilliseconds}ms');

      // 验证启动成功
      expect(find.byType(MaterialApp), findsOneWidget);

      // 基准：应用应在合理时间内启动（例如10秒内）
      expect(
        duration.inMilliseconds,
        lessThan(10000),
        reason: '应用启动时间应小于10秒',
      );
    });

    testWidgets('首屏渲染性能基准', (WidgetTester tester) async {
      // ========== 测量首屏渲染时间 ==========
      final startTime = DateTime.now();

      await tester.pumpWidget(const ValueFilterApp());

      // 第一帧渲染
      await tester.pump();

      final firstFrameTime = DateTime.now();
      final firstFrameDuration = firstFrameTime.difference(startTime);

      // 等待几帧，但不等待所有异步操作完成
      await tester.pump(const Duration(milliseconds: 100));

      final fullRenderTime = DateTime.now();
      final fullRenderDuration = fullRenderTime.difference(startTime);

      // ========== 输出性能指标 ==========
      // ignore: avoid_print
      print('【性能基准】首帧渲染时间: ${firstFrameDuration.inMilliseconds}ms');
      // ignore: avoid_print
      print('【性能基准】100ms后渲染时间: ${fullRenderDuration.inMilliseconds}ms');

      // 基准：首帧应快速渲染
      expect(
        firstFrameDuration.inMilliseconds,
        lessThan(5000),
        reason: '首帧渲染时间应小于5秒',
      );
    });

    testWidgets('Widget构建性能基准', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // ========== 测量Widget重建性能 ==========
      final startTime = DateTime.now();

      // 触发重建
      await tester.pump();

      final endTime = DateTime.now();
      final duration = endTime.difference(startTime);

      // ========== 输出性能指标 ==========
      // ignore: avoid_print
      print('【性能基准】Widget重建时间: ${duration.inMilliseconds}ms');

      // 基准：Widget重建应该很快（例如100ms内）
      expect(
        duration.inMilliseconds,
        lessThan(100),
        reason: 'Widget重建时间应小于100ms',
      );
    });

    testWidgets('内存使用基准', (WidgetTester tester) async {
      // ========== 初始内存状态 ==========
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pump();

      // 等待应用初始化
      await tester.pump(const Duration(milliseconds: 100));

      // ========== 输出内存指标 ==========
      // 注意：实际内存测量需要使用DevTools或平台特定工具
      // 这里仅记录基准点
      // ignore: avoid_print
      print('【性能基准】应用初始化完成，建立内存基准点');

      // 验证应用正常运行
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('动画性能基准', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pumpAndSettle();

      // ========== 测量动画性能 ==========
      final frames = <Duration>[];
      const animationDuration = Duration(seconds: 1);

      final startTime = DateTime.now();
      Duration elapsed = Duration.zero;

      // 收集帧时间
      while (elapsed < animationDuration) {
        final frameStart = DateTime.now();
        await tester.pump(const Duration(milliseconds: 16)); // ~60fps
        final frameEnd = DateTime.now();

        frames.add(frameEnd.difference(frameStart));
        elapsed = frameEnd.difference(startTime);
      }

      // ========== 计算性能指标 ==========
      if (frames.isNotEmpty) {
        final totalFrameTime = frames.fold<int>(
          0,
          (sum, duration) => sum + duration.inMicroseconds,
        );
        final avgFrameTime = totalFrameTime / frames.length;
        final fps = 1000000 / avgFrameTime; // 转换为FPS

        // ignore: avoid_print
        print('【性能基准】平均帧时间: ${(avgFrameTime / 1000).toStringAsFixed(2)}ms');
        // ignore: avoid_print
        print('【性能基准】平均FPS: ${fps.toStringAsFixed(2)}');

        // 基准：应保持合理的帧率（例如 >= 30fps）
        expect(fps, greaterThan(30), reason: '平均FPS应大于30');
      }
    });

    testWidgets('导航性能基准', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pump();

      await tester.pump(const Duration(milliseconds: 100));

      // ========== 测量导航性能 ==========
      // 查找导航按钮
      final navigationButtons = find.byIcon(Icons.settings_outlined);

      if (navigationButtons.evaluate().isNotEmpty) {
        final startTime = DateTime.now();

        // 执行导航
        await tester.tap(navigationButtons.first);
        await tester.pump(const Duration(milliseconds: 500));

        final endTime = DateTime.now();
        final duration = endTime.difference(startTime);

        // ========== 输出性能指标 ==========
        // ignore: avoid_print
        print('【性能基准】页面导航时间: ${duration.inMilliseconds}ms');

        // 基准：导航应该流畅（例如500ms内）
        expect(
          duration.inMilliseconds,
          lessThan(500),
          reason: '页面导航时间应小于500ms',
        );
      } else {
        // ignore: avoid_print
        print('【性能基准】未找到导航按钮，跳过导航性能测试');
      }
    });

    testWidgets('滚动性能基准', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pump();

      await tester.pump(const Duration(milliseconds: 100));

      // ========== 查找可滚动Widget ==========
      final scrollableWidgets = find.byType(Scrollable);

      if (scrollableWidgets.evaluate().isNotEmpty) {
        // ========== 测量滚动性能 ==========
        final startTime = DateTime.now();

        // 执行滚动操作
        await tester.drag(scrollableWidgets.first, const Offset(0, -300));
        await tester.pump(const Duration(milliseconds: 300));

        final endTime = DateTime.now();
        final duration = endTime.difference(startTime);

        // ========== 输出性能指标 ==========
        // ignore: avoid_print
        print('【性能基准】滚动操作时间: ${duration.inMilliseconds}ms');

        // 基准：滚动应该流畅（例如300ms内）
        expect(
          duration.inMilliseconds,
          lessThan(300),
          reason: '滚动操作时间应小于300ms',
        );
      } else {
        // ignore: avoid_print
        print('【性能基准】未找到可滚动Widget，跳过滚动性能测试');
      }
    });

    testWidgets('多次操作性能稳定性基准', (WidgetTester tester) async {
      await tester.pumpWidget(const ValueFilterApp());
      await tester.pump();

      // ========== 执行多次相同操作，测量性能稳定性 ==========
      final durations = <int>[];
      const iterations = 5;

      for (var i = 0; i < iterations; i++) {
        final startTime = DateTime.now();

        // 执行标准操作（例如重建）
        await tester.pump();

        final endTime = DateTime.now();
        durations.add(endTime.difference(startTime).inMilliseconds);
      }

      // ========== 计算性能稳定性指标 ==========
      final avgDuration = durations.reduce((a, b) => a + b) / iterations;
      final maxDuration = durations.reduce((a, b) => a > b ? a : b);
      final minDuration = durations.reduce((a, b) => a < b ? a : b);
      final variance = maxDuration - minDuration;

      // ========== 输出性能指标 ==========
      // ignore: avoid_print
      print('【性能基准】平均操作时间: ${avgDuration.toStringAsFixed(2)}ms');
      // ignore: avoid_print
      print('【性能基准】最大操作时间: ${maxDuration}ms');
      // ignore: avoid_print
      print('【性能基准】最小操作时间: ${minDuration}ms');
      // ignore: avoid_print
      print('【性能基准】性能波动: ${variance}ms');

      // 基准：性能应该稳定（波动小于50ms）
      expect(
        variance,
        lessThan(50),
        reason: '性能波动应小于50ms',
      );
    });
  });

  group('性能基准数据收集', () {
    test('生成性能基准报告', () {
      // ========== 生成基准报告 ==========
      final baselineReport = {
        'test_date': DateTime.now().toIso8601String(),
        'flutter_version': 'Flutter 3.x',
        'metrics': {
          'app_startup_ms': '<10000',
          'first_frame_ms': '<5000',
          'widget_rebuild_ms': '<100',
          'navigation_ms': '<500',
          'scroll_ms': '<300',
          'avg_fps': '>30',
          'performance_variance_ms': '<50',
        },
        'notes': [
          '这些是性能基准指标',
          '后续性能回归测试将与这些基准进行对比',
          '如果性能下降超过20%，应该进行优化',
        ],
      };

      // ignore: avoid_print
      print('【性能基准报告】');
      // ignore: avoid_print
      print('测试日期: ${baselineReport['test_date']}');
      // ignore: avoid_print
      print('性能指标:');
      final metrics = baselineReport['metrics'] as Map<String, String>;
      metrics.forEach((key, value) {
        // ignore: avoid_print
        print('  $key: $value');
      });

      expect(baselineReport, isNotNull);
      expect(baselineReport['metrics'], isNotEmpty);
    });
  });
}
