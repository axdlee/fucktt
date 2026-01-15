// ignore_for_file: unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last
import '../models/ocr_result_models.dart';

/// OCR文本处理辅助类
class OCRTextProcessor {
  /// 过滤和清理文本
  static String cleanText(String text) {
    // 移除多余的空白字符
    String cleaned = text.replaceAll(RegExp(r'\s+'), ' ');

    // 移除特殊字符
    final specialCharRegex = RegExp(r'[^\u4e00-\u9fff\w\s,.!?;:"' '(){}\[\]]');
    cleaned = cleaned.replaceAll(specialCharRegex, '');

    // 移除过短的行
    final lines = cleaned.split('\n');
    final filteredLines = lines.where((line) => line.trim().length >= 2);

    return filteredLines.join('\n').trim();
  }

  /// 检测文本语言
  static String detectLanguage(String text) {
    // 简单的语言检测逻辑
    final chineseRegex = RegExp(r'[\u4e00-\u9fff]');
    final englishRegex = RegExp(r'[a-zA-Z]');

    final chineseCount = chineseRegex.allMatches(text).length;
    final englishCount = englishRegex.allMatches(text).length;

    if (chineseCount > englishCount) {
      return 'zh';
    } else if (englishCount > 0) {
      return 'en';
    } else {
      return 'unknown';
    }
  }

  /// 检查边界框是否在指定区域内
  static bool isInRegion(BoundingBox box, BoundingBox region) {
    return box.left >= region.left &&
        box.top >= region.top &&
        box.left + box.width <= region.left + region.width &&
        box.top + box.height <= region.top + region.height;
  }

  /// 转换坐标矩形
  static BoundingBox convertRectFromRect(
    double left,
    double top,
    double width,
    double height,
  ) {
    return BoundingBox(
      left: left,
      top: top,
      width: width,
      height: height,
    );
  }
}
