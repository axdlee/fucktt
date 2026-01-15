// ignore_for_file: prefer_const_constructors, prefer_const_declarations, prefer_final_locals, prefer_final_fields, unawaited_futures, use_build_context_synchronously
import 'dart:typed_data';
import 'dart:math' as math;
import 'local_ocr_models.dart';
import 'local_ocr_engine_base.dart';

/// PaddleOCR引擎
class PaddleOCREngine extends LocalOCREngineBase {
  @override
  LocalOCREngine get engineType => LocalOCREngine.paddleOCR;

  @override
  List<String> get supportedLanguages => ['zh', 'en'];

  @override
  double get estimatedMemoryUsage => 40.0; // MB

  @override
  Future<void> initialize() async {
    await _copyModelFromAssets('assets/models/paddle_ocr_mobile.nb');
  }

  @override
  Future<LocalOCRResult> recognize(Uint8List imageData) async {
    await Future.delayed(Duration(milliseconds: 600));
    return _createResult('PaddleOCR识别结果：专门优化的中文OCR引擎', 0.94);
  }

  Future<void> _copyModelFromAssets(String assetPath) async {
    // 模型文件复制逻辑
  }

  LocalOCRResult _createResult(String text, double confidence) {
    return LocalOCRResult(
      text: text,
      confidence: confidence,
      engine: engineType,
      processingTime: Duration(milliseconds: 200 + math.Random().nextInt(600)),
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
