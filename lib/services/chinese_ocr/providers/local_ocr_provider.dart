// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';
import 'dart:typed_data';
import '../../../models/ocr_models.dart';
import '../core/ocr_provider_interface.dart';

/// 本地离线OCR提供商实现
/// 可集成TensorFlow Lite、PaddleOCR等离线方案
class LocalOCRProvider implements IOCRProvider {
  LocalOCRProvider();

  @override
  OCRProvider get provider => OCRProvider.local;

  @override
  Future<OCRResult> extractText(Uint8List imageData) async {
    log('📱 使用本地离线OCR (开发中)');

    // TODO: 集成实际的本地OCR实现
    // 可选方案：
    // 1. TensorFlow Lite模型
    // 2. PaddleOCR移动端版本
    // 3. 其他开源OCR解决方案

    // 模拟本地OCR结果
    return const OCRResult(
      fullText: '这是本地OCR识别的模拟结果',
      textBlocks: [
        TextBlock(
          text: '这是本地OCR识别的模拟结果',
          confidence: 0.88,
          boundingBox: BoundingBox(
            left: 50,
            top: 100,
            width: 200,
            height: 30,
          ),
          language: 'zh',
          lines: [],
        ),
      ],
      confidence: 0.88,
      language: 'zh',
    );
  }

  @override
  Future<bool> isAvailable() async {
    // TODO: 检查本地模型是否已下载和初始化
    log('本地OCR当前不可用（待实现）');
    return false;
  }
}
