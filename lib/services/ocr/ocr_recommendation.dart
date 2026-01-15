// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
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
