// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:google_ml_kit/google_ml_kit.dart' as mlkit;
import 'dart:developer';
import 'package:flutter/services.dart';

import 'ocr_text_processor.dart';
import '../models/ocr_result_models.dart';

/// OCR文本识别服务
/// 现在作为OCRServiceManager的包装器，保持向后兼容
class OCRService {
  static OCRService? _instance;
  static OCRService get instance => _instance ??= OCRService._();

  OCRService._();

  late final mlkit.TextRecognizer _textRecognizer;
  bool _isInitialized = false;

  /// 初始化OCR服务
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // 优先尝试初始化Google ML Kit
      _textRecognizer =
          mlkit.TextRecognizer(script: mlkit.TextRecognitionScript.chinese);
      _isInitialized = true;
      log('✅ Google ML Kit OCR服务初始化成功');
    } catch (e) {
      log('⚠️ Google ML Kit OCR服务初始化失败: $e');
      log('💡 这在国内是正常现象，将使用国产OCR服务作为替代');
      _isInitialized = false;
      throw Exception('Google ML Kit OCR服务初始化失败');
    }
  }

  /// 从图片中提取文本
  Future<OCRResult> extractTextFromImage(Uint8List imageData) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      // 创建InputImage
      final inputImage = mlkit.InputImage.fromBytes(
        bytes: imageData,
        metadata: mlkit.InputImageMetadata(
          size: const Size(1080, 1920), // 默认屏幕尺寸，实际应用中需要动态获取
          rotation: mlkit.InputImageRotation.rotation0deg,
          format: mlkit.InputImageFormat.nv21,
          bytesPerRow: 1080,
        ),
      );

      // 执行文本识别
      final recognizedText = await _textRecognizer.processImage(inputImage);

      // 解析结果
      return _parseRecognitionResult(recognizedText);
    } catch (e) {
      log('文本识别失败: $e');
      return OCRResult(
        fullText: '',
        textBlocks: [],
        confidence: 0.0,
        language: 'zh',
      );
    }
  }

  /// 从图片路径提取文本
  Future<OCRResult> extractTextFromPath(String imagePath) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final inputImage = mlkit.InputImage.fromFilePath(imagePath);
      final recognizedText = await _textRecognizer.processImage(inputImage);
      return _parseRecognitionResult(recognizedText);
    } catch (e) {
      log('从文件识别文本失败: $e');
      return OCRResult(
        fullText: '',
        textBlocks: [],
        confidence: 0.0,
        language: 'zh',
      );
    }
  }

  /// 批量处理多张图片
  Future<List<OCRResult>> extractTextFromImages(List<Uint8List> images) async {
    final results = <OCRResult>[];

    for (final imageData in images) {
      try {
        final result = await extractTextFromImage(imageData);
        results.add(result);
      } catch (e) {
        log('批量识别中的图片处理失败: $e');
        results.add(OCRResult(
          fullText: '',
          textBlocks: [],
          confidence: 0.0,
          language: 'zh',
        ));
      }
    }

    return results;
  }

  /// 解析识别结果
  OCRResult _parseRecognitionResult(mlkit.RecognizedText recognizedText) {
    final textBlocks = <TextBlock>[];
    double totalConfidence = 0.0;
    int blockCount = 0;

    for (final block in recognizedText.blocks) {
      final textBlock = TextBlock(
        text: block.text,
        confidence: 0.95, // Google ML Kit不再提供confidence，使用默认高置信度
        boundingBox: OCRTextProcessor.convertRectFromRect(
          block.boundingBox.left,
          block.boundingBox.top,
          block.boundingBox.width,
          block.boundingBox.height,
        ),
        language: OCRTextProcessor.detectLanguage(block.text),
        lines: block.lines
            .map((line) => TextLine(
                  text: line.text,
                  confidence: 0.95, // 默认置信度
                  boundingBox: OCRTextProcessor.convertRectFromRect(
                    line.boundingBox.left,
                    line.boundingBox.top,
                    line.boundingBox.width,
                    line.boundingBox.height,
                  ),
                  elements: line.elements
                      .map((element) => TextElement(
                            text: element.text,
                            confidence: 0.95, // 默认置信度
                            boundingBox: OCRTextProcessor.convertRectFromRect(
                              element.boundingBox.left,
                              element.boundingBox.top,
                              element.boundingBox.width,
                              element.boundingBox.height,
                            ),
                          ))
                      .toList(),
                ))
            .toList(),
      );

      textBlocks.add(textBlock);
      totalConfidence += 0.95; // 使用默认置信度
      blockCount++;
    }

    final averageConfidence =
        blockCount > 0 ? totalConfidence / blockCount : 0.0;

    return OCRResult(
      fullText: recognizedText.text,
      textBlocks: textBlocks,
      confidence: averageConfidence,
      language: OCRTextProcessor.detectLanguage(recognizedText.text),
    );
  }

  /// 过滤和清理文本
  String cleanText(String text) {
    return OCRTextProcessor.cleanText(text);
  }

  /// 提取特定区域的文本
  Future<OCRResult> extractTextFromRegion(
    Uint8List imageData,
    BoundingBox region,
  ) async {
    try {
      // 这里应该先裁剪图片到指定区域，然后进行OCR
      // 简化实现，直接对整个图片进行OCR
      final result = await extractTextFromImage(imageData);

      // 过滤出在指定区域内的文本块
      final filteredBlocks = result.textBlocks.where((block) {
        return OCRTextProcessor.isInRegion(block.boundingBox, region);
      }).toList();

      final filteredText = filteredBlocks.map((block) => block.text).join('\n');

      return OCRResult(
        fullText: filteredText,
        textBlocks: filteredBlocks,
        confidence: result.confidence,
        language: result.language,
      );
    } catch (e) {
      log('区域文本提取失败: $e');
      rethrow;
    }
  }

  /// 获取支持的语言列表
  List<String> getSupportedLanguages() {
    return ['zh', 'en', 'ja', 'ko', 'fr', 'de', 'es', 'it', 'pt', 'ru'];
  }

  /// 释放资源
  Future<void> dispose() async {
    if (_isInitialized) {
      await _textRecognizer.close();
      _isInitialized = false;
    }
  }
}
