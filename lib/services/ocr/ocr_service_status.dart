// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'ocr_strategy.dart';

/// OCR服务状态
class OCRServiceStatus {
  final OCRStrategy currentStrategy;
  final bool googleMLKitAvailable;
  final bool chineseOCRAvailable;
  final bool isInChina;

  OCRServiceStatus({
    required this.currentStrategy,
    required this.googleMLKitAvailable,
    required this.chineseOCRAvailable,
    required this.isInChina,
  });

  bool get hasAnyService => googleMLKitAvailable || chineseOCRAvailable;

  String get statusSummary {
    if (!hasAnyService) return '❌ 无可用OCR服务';
    if (googleMLKitAvailable && chineseOCRAvailable) return '✅ 所有OCR服务可用';
    if (googleMLKitAvailable) return '⚠️ 仅Google ML Kit可用';
    if (chineseOCRAvailable) return '⚠️ 仅国产OCR可用';
    return '❓ 未知状态';
  }
}
