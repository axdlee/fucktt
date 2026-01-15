// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// OCR策略枚举
enum OCRStrategy {
  googleOnly('仅使用Google ML Kit'),
  chineseOnly('仅使用国产OCR'),
  googleFirst('Google优先，国产备用'),
  chineseFirst('国产优先，Google备用'),
  auto('自动选择最佳方案');

  const OCRStrategy(this.displayName);
  final String displayName;
}
