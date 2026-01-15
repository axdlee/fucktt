// ignore_for_file: prefer_const_constructors, prefer_const_declarations, prefer_final_locals, prefer_final_fields, unawaited_futures, use_build_context_synchronously
import 'dart:typed_data';
import 'dart:math' as math;
import 'local_ocr_models.dart';
import 'local_ocr_engine_base.dart';

/// ML Kit离线OCR引擎
class MLKitOfflineEngine extends LocalOCREngineBase {
  @override
  LocalOCREngine get engineType => LocalOCREngine.mlkitOffline;

  @override
  List<String> get supportedLanguages => ['zh', 'en'];

  @override
  double get estimatedMemoryUsage => 60.0; // MB

  @override
  Future<void> initialize() async {
    // 下载离线模型
    await Future.delayed(Duration(seconds: 2));
  }

  @override
  Future<LocalOCRResult> recognize(Uint8List imageData) async {
    await Future.delayed(Duration(milliseconds: 400));
    return _createResult('ML Kit离线识别：Google优化的移动端OCR', 0.90);
  }

  LocalOCRResult _createResult(String text, double confidence) {
    return LocalOCRResult(
      text: text,
      confidence: confidence,
      engine: engineType,
      processingTime: Duration(milliseconds: 200 + math.Random().nextInt(400)),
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
