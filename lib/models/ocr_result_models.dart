// ignore_for_file: comment_references, dangling_library_doc_comments
/// OCR结果数据模型

/// OCR识别结果
class OCRResult {
  final String fullText;
  final List<TextBlock> textBlocks;
  final double confidence;
  final String language;

  OCRResult({
    required this.fullText,
    required this.textBlocks,
    required this.confidence,
    required this.language,
  });

  /// 是否为空结果
  bool get isEmpty => fullText.trim().isEmpty;

  /// 文本块数量
  int get blockCount => textBlocks.length;

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'fullText': fullText,
      'textBlocks': textBlocks.map((block) => block.toJson()).toList(),
      'confidence': confidence,
      'language': language,
    };
  }
}

/// 文本块
class TextBlock {
  final String text;
  final double confidence;
  final BoundingBox boundingBox;
  final String language;
  final List<TextLine> lines;

  TextBlock({
    required this.text,
    required this.confidence,
    required this.boundingBox,
    required this.language,
    required this.lines,
  });

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'confidence': confidence,
      'boundingBox': boundingBox.toJson(),
      'language': language,
      'lines': lines.map((line) => line.toJson()).toList(),
    };
  }
}

/// 文本行
class TextLine {
  final String text;
  final double confidence;
  final BoundingBox boundingBox;
  final List<TextElement> elements;

  TextLine({
    required this.text,
    required this.confidence,
    required this.boundingBox,
    required this.elements,
  });

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'confidence': confidence,
      'boundingBox': boundingBox.toJson(),
      'elements': elements.map((element) => element.toJson()).toList(),
    };
  }
}

/// 文本元素
class TextElement {
  final String text;
  final double confidence;
  final BoundingBox boundingBox;

  TextElement({
    required this.text,
    required this.confidence,
    required this.boundingBox,
  });

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'confidence': confidence,
      'boundingBox': boundingBox.toJson(),
    };
  }
}

/// 边界框
class BoundingBox {
  final double left;
  final double top;
  final double width;
  final double height;

  BoundingBox({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  double get right => left + width;
  double get bottom => top + height;

  Map<String, dynamic> toJson() {
    return {
      'left': left,
      'top': top,
      'width': width,
      'height': height,
    };
  }
}
