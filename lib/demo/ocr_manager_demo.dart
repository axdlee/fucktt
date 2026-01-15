// ignore_for_file: avoid_print, prefer_const_declarations
import 'dart:async';
import 'dart:developer';

import '../services/ocr_service_manager.dart';
import 'helpers/ocr_demo_helper.dart';
import 'helpers/chinese_ocr_advantages.dart';
import '../services/ocr/ocr_strategy.dart';

/// 🧪 OCR服务管理器演示
/// 展示Google ML Kit和国产OCR服务的切换和使用
class OCRManagerDemo {
  /// 运行完整的OCR服务演示
  static Future<void> runDemo() async {
    log('🚀 === OCR服务管理器演示开始 ===', name: 'ocr_manager_demo');
    log('📅 演示时间: ${DateTime.now()}', name: 'ocr_manager_demo');
    log('🎯 目标: 展示国产OCR服务在国内的优势', name: 'ocr_manager_demo');
    log('', name: 'ocr_manager_demo');

    final manager = OCRServiceManager.instance;

    try {
      // 第一步：初始化OCR服务管理器
      await _initializeDemo(manager);

      // 第二步：环境检测和服务状态
      await _showServiceStatus(manager);

      // 第三步：展示推荐配置
      await _showRecommendations(manager);

      // 第四步：演示策略切换
      await _demonstrateStrategySwitching(manager);

      // 第五步：模拟OCR识别测试
      await _simulateOCRRecognition(manager);

      // 第六步：性能对比测试
      await _performanceComparison(manager);

      log('🎉 === OCR服务管理器演示完成 ===', name: 'ocr_manager_demo');
    } catch (e) {
      log('❌ 演示过程中出现错误: $e', name: 'ocr_manager_demo');
    }
  }

  /// 初始化演示
  static Future<void> _initializeDemo(OCRServiceManager manager) async {
    log('📋 第一步: 初始化OCR服务管理器', name: 'ocr_manager_demo');
    log('', name: 'ocr_manager_demo');

    try {
      await manager.initialize();
      log('✅ OCR服务管理器初始化成功', name: 'ocr_manager_demo');
    } catch (e) {
      log('❌ 初始化失败: $e', name: 'ocr_manager_demo');
      rethrow;
    }

    log('', name: 'ocr_manager_demo');
  }

  /// 显示服务状态
  static Future<void> _showServiceStatus(OCRServiceManager manager) async {
    log('📊 第二步: 检查服务状态', name: 'ocr_manager_demo');
    log('', name: 'ocr_manager_demo');

    final status = manager.getStatus();

    log('🌍 环境检测: ${status.isInChina ? "中国大陆" : "海外"}',
        name: 'ocr_manager_demo');
    log('📈 整体状态: ${status.statusSummary}', name: 'ocr_manager_demo');
    log('🎯 当前策略: ${status.currentStrategy.displayName}',
        name: 'ocr_manager_demo');
    log('🤖 Google ML Kit: ${status.googleMLKitAvailable ? "✅ 可用" : "❌ 不可用"}');
    log('🇨🇳 国产OCR服务: ${status.chineseOCRAvailable ? "✅ 可用" : "❌ 不可用"}',
        name: 'ocr_manager_demo');

    if (status.isInChina && !status.googleMLKitAvailable) {
      log('', name: 'ocr_manager_demo');
      log('💡 检测到您在国内环境，Google ML Kit不可用是正常现象', name: 'ocr_manager_demo');
      log('   建议使用国产OCR服务，具有以下优势：', name: 'ocr_manager_demo');
      log('   • 网络连接稳定', name: 'ocr_manager_demo');
      log('   • 中文识别准确度高', name: 'ocr_manager_demo');
      log('   • 无需Google Play服务', name: 'ocr_manager_demo');
      log('   • 支持多种国产手机', name: 'ocr_manager_demo');
    }

    log('', name: 'ocr_manager_demo');
  }

  /// 显示推荐配置
  static Future<void> _showRecommendations(OCRServiceManager manager) async {
    log('💡 第三步: 显示推荐配置', name: 'ocr_manager_demo');
    log('', name: 'ocr_manager_demo');

    final recommendation = manager.getRecommendation();

    log('🎯 推荐策略: ${recommendation.recommendedStrategy.displayName}',
        name: 'ocr_manager_demo');
    log('📝 推荐理由: ${recommendation.reason}', name: 'ocr_manager_demo');
    log('', name: 'ocr_manager_demo');
    log('🔄 备选方案:', name: 'ocr_manager_demo');
    for (final alternative in recommendation.alternatives) {
      log('   $alternative', name: 'ocr_manager_demo');
    }

    log('', name: 'ocr_manager_demo');
  }

  /// 演示策略切换
  static Future<void> _demonstrateStrategySwitching(
      OCRServiceManager manager) async {
    log('🔄 第四步: 演示策略切换', name: 'ocr_manager_demo');
    log('', name: 'ocr_manager_demo');

    final strategies = [
      OCRStrategy.auto,
      OCRStrategy.chineseFirst,
      OCRStrategy.chineseOnly,
    ];

    for (final strategy in strategies) {
      log('🔧 切换到策略: ${strategy.displayName}', name: 'ocr_manager_demo');
      manager.setStrategy(strategy);

      final status = manager.getStatus();
      log('   当前状态: ${status.currentStrategy.displayName}',
          name: 'ocr_manager_demo');
      log('', name: 'ocr_manager_demo');
    }
  }

  /// 模拟OCR识别测试
  static Future<void> _simulateOCRRecognition(OCRServiceManager manager) async {
    log('🔍 第五步: 模拟OCR识别测试', name: 'ocr_manager_demo');
    log('', name: 'ocr_manager_demo');

    final testCases = OCRDemoHelper.getTestCases();

    for (final testCase in testCases) {
      log('📱 测试用例: ${testCase['name']}', name: 'ocr_manager_demo');
      log('   类型: ${testCase['type']}', name: 'ocr_manager_demo');
      log('   期望结果: ${testCase['expected']}', name: 'ocr_manager_demo');

      try {
        final result = await OCRDemoHelper.simulateOCRResult(
            testCase['expected'] as String);

        log('   ✅ 识别结果: ${result.fullText}', name: 'ocr_manager_demo');
        log('   📊 置信度: ${(result.confidence * 100).toStringAsFixed(1)}%',
            name: 'ocr_manager_demo');
        log('   🌐 语言: ${result.language}', name: 'ocr_manager_demo');
      } catch (e) {
        log('   ❌ 识别失败: $e', name: 'ocr_manager_demo');
      }

      log('', name: 'ocr_manager_demo');
    }
  }

  /// 性能对比测试
  static Future<void> _performanceComparison(OCRServiceManager manager) async {
    log('⚡ 第六步: 性能对比测试', name: 'ocr_manager_demo');
    log('', name: 'ocr_manager_demo');

    final testText = '价值观内容过滤器测试文本';

    final strategies = [
      OCRStrategy.chineseFirst,
      OCRStrategy.auto,
    ];

    for (final strategy in strategies) {
      log('🧪 测试策略: ${strategy.displayName}', name: 'ocr_manager_demo');
      manager.setStrategy(strategy);

      final stopwatch = Stopwatch()..start();

      try {
        final result = await OCRDemoHelper.simulateOCRResult(testText);
        stopwatch.stop();

        final duration = stopwatch.elapsedMilliseconds;
        log('   ⏱️ 识别耗时: ${duration}ms', name: 'ocr_manager_demo');
        log('   📊 置信度: ${(result.confidence * 100).toStringAsFixed(1)}%',
            name: 'ocr_manager_demo');
        log('   ✅ 状态: 成功', name: 'ocr_manager_demo');
        log('   ${OCRDemoHelper.evaluatePerformance(duration)}',
            name: 'ocr_manager_demo');
      } catch (e) {
        stopwatch.stop();
        log('   ❌ 识别失败: $e', name: 'ocr_manager_demo');
        log('   ⏱️ 失败耗时: ${stopwatch.elapsedMilliseconds}ms',
            name: 'ocr_manager_demo');
      }

      log('', name: 'ocr_manager_demo');
    }
  }
}

/// 主函数 - 运行OCR演示
void main() async {
  await OCRManagerDemo.runDemo();
  log('', name: 'ocr_manager_demo');
  ChineseOCRAdvantages.showAdvantages();
}
