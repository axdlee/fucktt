import 'ocr_strategy.dart';

/// OCR推荐配置
class OCRRecommendation {
  final OCRStrategy recommendedStrategy;
  final String reason;
  final List<String> alternatives;

  OCRRecommendation({
    required this.recommendedStrategy,
    required this.reason,
    required this.alternatives,
  });
}
