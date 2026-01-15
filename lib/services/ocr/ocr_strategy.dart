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
