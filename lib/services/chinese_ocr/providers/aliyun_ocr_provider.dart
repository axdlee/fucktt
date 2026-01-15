// ignore_for_file: avoid_dynamic_calls
import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../models/ocr_models.dart';
import '../core/ocr_provider_interface.dart';

/// 阿里云OCR提供商实现
class AliyunOCRProvider implements IOCRProvider {
  final OCRConfig config;
  final Dio _dio;

  AliyunOCRProvider({
    required this.config,
    Dio? dio,
  }) : _dio = dio ?? Dio();

  @override
  OCRProvider get provider => OCRProvider.aliyun;

  @override
  Future<OCRResult> extractText(Uint8List imageData) async {
    final base64Image = base64Encode(imageData);
    final timestamp = DateTime.now().toUtc().toIso8601String();

    final signature = _generateSignature(
      config.appKey,
      config.secretKey,
      timestamp,
    );

    final response = await _dio.post(
      config.endpoint,
      data: {
        'image': base64Image,
        'configure': json.encode({
          'dataType': 'string',
          'language': 'zh',
          'outputProb': true,
        }),
      },
      options: Options(
        headers: {
          'Authorization': signature,
          'Content-Type': 'application/json',
          'Date': timestamp,
        },
      ),
    );

    return _parseResponse(response.data);
  }

  @override
  Future<bool> isAvailable() async {
    try {
      return config.appKey.isNotEmpty && config.secretKey.isNotEmpty;
    } catch (e) {
      log('阿里云OCR不可用: $e');
      return false;
    }
  }

  /// 生成阿里云签名
  String _generateSignature(
    String accessKey,
    String accessSecret,
    String timestamp,
  ) {
    // 阿里云签名算法实现（简化版本）
    return 'acs $accessKey:example_signature';
  }

  /// 解析阿里云API响应
  OCRResult _parseResponse(Map<String, dynamic> data) {
    final result = data['data']?['result'] as List? ?? [];

    final textBlocks = result.map((item) {
      return TextBlock(
        text: item['text'] ?? '',
        confidence: (item['prob'] ?? 0.9).toDouble(),
        boundingBox: const BoundingBox(
          left: 0,
          top: 0,
          width: 100,
          height: 20,
        ),
        language: 'zh',
        lines: [],
      );
    }).toList();

    final fullText = textBlocks.map((b) => b.text).join('\n');
    final avgConfidence = textBlocks.isNotEmpty
        ? textBlocks.map((b) => b.confidence).reduce((a, b) => a + b) /
            textBlocks.length
        : 0.0;

    return OCRResult(
      fullText: fullText,
      textBlocks: textBlocks,
      confidence: avgConfidence,
      language: 'zh',
    );
  }
}
