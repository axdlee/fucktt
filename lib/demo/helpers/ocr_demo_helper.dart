// ignore_for_file: avoid_print
import '../../models/ocr_models.dart';
import 'dart:async';

/// OCR演示辅助类
///
/// 提供模拟OCR识别的功能和测试数据
class OCRDemoHelper {
  /// 模拟OCR识别结果
  static Future<OCRResult> simulateOCRResult(String text) async {
    // 模拟网络延迟
    await Future.delayed(Duration(milliseconds: 500 + (text.length * 10)));

    // 模拟识别置信度（基于文本长度和复杂度）
    double confidence = 0.85;
    if (text.contains(RegExp(r'[0-9]'))) confidence += 0.05; // 包含数字
    if (text.contains(RegExp(r'[a-zA-Z]'))) confidence += 0.03; // 包含英文
    if (text.length > 20) confidence += 0.02; // 长文本
    confidence = confidence > 1.0 ? 1.0 : confidence;

    return OCRResult(
      fullText: text,
      textBlocks: [
        TextBlock(
          text: text,
          confidence: confidence,
          boundingBox: BoundingBox(
            left: 10,
            top: 10,
            width: text.length * 12.0,
            height: 24,
          ),
          language: 'zh',
          lines: [
            TextLine(
              text: text,
              confidence: confidence,
              boundingBox: BoundingBox(
                left: 10,
                top: 10,
                width: text.length * 12.0,
                height: 24,
              ),
              elements: [],
            ),
          ],
        ),
      ],
      confidence: confidence,
      language: text.contains(RegExp(r'[a-zA-Z]')) ? 'zh-en' : 'zh',
    );
  }

  /// 获取测试用例
  static List<Map<String, dynamic>> getTestCases() {
    return [
      {
        'name': '今日头条新闻标题',
        'expected': '科技创新助力乡村振兴发展',
        'type': '标题识别',
      },
      {
        'name': '今日头条正文内容',
        'expected': '人工智能技术在农业领域应用越来越广泛，智能农机正在改变传统农业模式。',
        'type': '正文识别',
      },
      {
        'name': '今日头条评论区',
        'expected': '这种技术真的很棒！希望能在我们这里也推广使用。',
        'type': '评论识别',
      },
    ];
  }

  /// 评估性能评级
  static String evaluatePerformance(int durationMs) {
    if (durationMs < 1000) {
      return '🏆 性能评级: 优秀 (< 1秒)';
    } else if (durationMs < 3000) {
      return '🥇 性能评级: 良好 (1-3秒)';
    } else {
      return '🥉 性能评级: 一般 (> 3秒)';
    }
  }
}
