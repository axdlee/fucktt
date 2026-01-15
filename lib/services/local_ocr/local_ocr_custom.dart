import 'dart:typed_data';
import 'dart:math' as math;
import 'local_ocr_models.dart';
import 'local_ocr_engine_base.dart';

/// 自定义OCR引擎
class CustomOCREngine extends LocalOCREngineBase {
  @override
  LocalOCREngine get engineType => LocalOCREngine.custom;

  @override
  List<String> get supportedLanguages => ['zh', 'en'];

  @override
  double get estimatedMemoryUsage => 35.0; // MB

  @override
  Future<void> initialize() async {
    // 自定义引擎初始化
  }

  @override
  Future<LocalOCRResult> recognize(Uint8List imageData) async {
    return _createResult('自定义OCR引擎识别结果', 0.88);
  }

  LocalOCRResult _createResult(String text, double confidence) {
    return LocalOCRResult(
      text: text,
      confidence: confidence,
      engine: engineType,
      processingTime: Duration(milliseconds: 200 + math.Random().nextInt(500)),
      boundingBoxes: [
        BoundingBox(
          left: (10 + math.Random().nextInt(50)).toDouble(),
          top: (10 + math.Random().nextInt(50)).toDouble(),
          width: text.length * 12.0 + math.Random().nextInt(100).toDouble(),
          height: 24.0 + math.Random().nextInt(10).toDouble(),
        ),
      ],
    );
  }
}
