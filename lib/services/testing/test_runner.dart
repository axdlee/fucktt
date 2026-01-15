// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';

/// 测试结果
class TestResult {
  final String name;
  final bool passed;
  final String? error;
  final Duration duration;

  TestResult(
      {required this.name,
      required this.passed,
      this.error,
      required this.duration});
}

/// 测试摘要
class TestSummary {
  final int totalCount;
  final int passedCount;
  final int failedCount;
  final double successRate;
  final Duration totalDuration;
  final List<TestResult> results;

  TestSummary({
    required this.totalCount,
    required this.passedCount,
    required this.failedCount,
    required this.successRate,
    required this.totalDuration,
    required this.results,
  });
}

/// 测试运行器
class TestRunner {
  static final List<TestResult> _results = [];
  static List<TestResult> get results => List.unmodifiable(_results);

  static Future<TestResult> runTest(
      String name, Future<bool> Function() test) async {
    log('🧪 开始测试: $name');
    final stopwatch = Stopwatch()..start();
    try {
      final passed = await test();
      stopwatch.stop();
      final result =
          TestResult(name: name, passed: passed, duration: stopwatch.elapsed);
      log(passed
          ? '✅ 测试通过: $name (${stopwatch.elapsedMilliseconds}ms)'
          : '❌ 测试失败: $name');
      _results.add(result);
      return result;
    } catch (e) {
      stopwatch.stop();
      log('💥 测试异常: $name - $e');
      final result = TestResult(
          name: name,
          passed: false,
          error: e.toString(),
          duration: stopwatch.elapsed);
      _results.add(result);
      return result;
    }
  }

  static Future<List<TestResult>> runTests(
      Map<String, Future<bool> Function()> tests) async {
    _results.clear();
    log('📋 开始运行 ${tests.length} 个测试...\n');
    final results = <TestResult>[];
    for (final entry in tests.entries) {
      results.add(await runTest(entry.key, entry.value));
    }
    _printSummary();
    return results;
  }

  static void _printSummary() {
    final passed = _results.where((r) => r.passed).length;
    final totalTime =
        _results.fold<int>(0, (sum, r) => sum + r.duration.inMilliseconds);
    log('\n📊 测试摘要: 总计${_results.length}, 通过$passed, 失败${_results.length - passed}, 耗时${totalTime}ms\n');
  }

  static void clear() => _results.clear();
}
