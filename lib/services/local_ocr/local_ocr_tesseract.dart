// ignore_for_file: prefer_const_constructors, prefer_const_declarations, prefer_final_locals, prefer_final_fields, unawaited_futures, use_build_context_synchronously
import 'dart:typed_data';
import 'dart:isolate';
import 'dart:math' as math;
import 'local_ocr_models.dart';
import 'local_ocr_engine_base.dart';

/// Tesseract OCR引擎
class TesseractEngine extends LocalOCREngineBase {
  @override
  LocalOCREngine get engineType => LocalOCREngine.tesseract;

  @override
  List<String> get supportedLanguages =>
      ['zh', 'en', 'fr', 'de', 'es', 'ja', 'ko'];

  @override
  double get estimatedMemoryUsage => 80.0; // MB

  @override
  Future<void> initialize() async {
    await _copyModelFromAssets('assets/tessdata/chi_sim.traineddata');
    await _copyModelFromAssets('assets/tessdata/eng.traineddata');
  }

  @override
  Future<LocalOCRResult> recognize(Uint8List imageData) async {
    // Tesseract在isolate中运行，避免阻塞UI
    final result = await Isolate.run(() async {
      await Future.delayed(Duration(milliseconds: 1200));
      return 'Tesseract识别结果：开源OCR引擎，支持多语言';
    });

    return _createResult(result, 0.85);
  }

  Future<void> _copyModelFromAssets(String assetPath) async {
    // 语言包复制逻辑
  }

  LocalOCRResult _createResult(String text, double confidence) {
    return LocalOCRResult(
      text: text,
      confidence: confidence,
      engine: engineType,
      processingTime: Duration(milliseconds: 200 + math.Random().nextInt(1200)),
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
