// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// 本地OCR引擎枚举
enum LocalOCREngine {
  tflite('TensorFlow Lite'),
  paddleOCR('PaddleOCR'),
  tesseract('Tesseract'),
  mlkitOffline('ML Kit离线'),
  custom('自定义引擎');

  const LocalOCREngine(this.displayName);
  final String displayName;
}

/// 本地OCR识别结果
class LocalOCRResult {
  final String text;
  final double confidence;
  final LocalOCREngine engine;
  final Duration processingTime;
  final List<BoundingBox> boundingBoxes;

  LocalOCRResult({
    required this.text,
    required this.confidence,
    required this.engine,
    required this.processingTime,
    required this.boundingBoxes,
  });

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'confidence': confidence,
      'engine': engine.displayName,
      'processingTime': processingTime.inMilliseconds,
      'boundingBoxes': boundingBoxes
          .map((box) => {
                'left': box.left,
                'top': box.top,
                'width': box.width,
                'height': box.height,
              })
          .toList(),
    };
  }
}

/// 本地OCR引擎信息
class LocalOCREngineInfo {
  final LocalOCREngine currentEngine;
  final bool isInitialized;
  final String? modelPath;
  final List<String> supportedLanguages;
  final double memoryUsage;

  LocalOCREngineInfo({
    required this.currentEngine,
    required this.isInitialized,
    required this.modelPath,
    required this.supportedLanguages,
    required this.memoryUsage,
  });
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
}
