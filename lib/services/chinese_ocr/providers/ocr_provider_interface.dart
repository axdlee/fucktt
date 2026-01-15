import 'dart:typed_data';
import '../../../models/ocr_models.dart';

/// OCR提供商抽象接口
abstract class OCRProviderInterface {
  /// OCR提供商类型
  OCRProvider get providerType;

  /// 执行OCR识别
  Future<OCRResult> recognize(Uint8List imageData);

  /// 初始化提供商
  Future<void> initialize();
}
