// ignore_for_file: comment_references, dangling_library_doc_comments
/// OCR相关数据模型
/// 包含OCR提供商、配置、结果等数据结构

/// OCR提供商枚举
enum OCRProvider {
  baidu('百度OCR'),
  tencent('腾讯OCR'),
  aliyun('阿里云OCR'),
  iflytek('科大讯飞OCR'),
  local('本地离线OCR');

  const OCRProvider(this.displayName);
  final String displayName;
}

/// OCR配置
class OCRConfig {
  final String appKey;
  final String secretKey;
  final String endpoint;

  const OCRConfig({
    required this.appKey,
    required this.secretKey,
    required this.endpoint,
  });
}

/// OCR结果数据结构
class OCRResult {
  final String fullText;
  final List<TextBlock> textBlocks;
  final double confidence;
  final String language;

  const OCRResult({
    required this.fullText,
    required this.textBlocks,
    required this.confidence,
    required this.language,
  });
}

/// 文本块
class TextBlock {
  final String text;
  final double confidence;
  final BoundingBox boundingBox;
  final String language;
  final List<TextLine> lines;

  const TextBlock({
    required this.text,
    required this.confidence,
    required this.boundingBox,
    required this.language,
    required this.lines,
  });
}

/// 文本行
class TextLine {
  final String text;
  final double confidence;
  final BoundingBox boundingBox;
  final List<TextElement> elements;

  const TextLine({
    required this.text,
    required this.confidence,
    required this.boundingBox,
    required this.elements,
  });
}

/// 文本元素
class TextElement {
  final String text;
  final double confidence;
  final BoundingBox boundingBox;

  const TextElement({
    required this.text,
    required this.confidence,
    required this.boundingBox,
  });
}

/// 边界框
class BoundingBox {
  final double left;
  final double top;
  final double width;
  final double height;

  const BoundingBox({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });
}
