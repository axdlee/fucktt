// ignore_for_file: avoid_dynamic_calls
import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../models/ocr_models.dart';
import '../core/ocr_provider_interface.dart';

/// 腾讯云OCR提供商实现
class TencentOCRProvider implements IOCRProvider {
  final OCRConfig config;
  final Dio _dio;

  TencentOCRProvider({
    required this.config,
    Dio? dio,
  }) : _dio = dio ?? Dio();

  @override
  OCRProvider get provider => OCRProvider.tencent;

  @override
  Future<OCRResult> extractText(Uint8List imageData) async {
    final base64Image = base64Encode(imageData);
    final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final signature = _generateSignature(
      config.appKey,
      config.secretKey,
      timestamp,
      base64Image,
    );

    final response = await _dio.post(
      config.endpoint,
      data: {
        'Action': 'GeneralBasicOCR',
        'Version': '2018-11-19',
        'Region': 'ap-beijing',
        'ImageBase64': base64Image,
        'LanguageType': 'zh',
      },
      options: Options(
        headers: {
          'Authorization': signature,
          'Content-Type': 'application/json; charset=utf-8',
          'Host': 'ocr.tencentcloudapi.com',
          'X-TC-Action': 'GeneralBasicOCR',
          'X-TC-Timestamp': timestamp.toString(),
          'X-TC-Version': '2018-11-19',
        },
      ),
    );

    return _parseResponse(response.data);
  }

  @override
  Future<bool> isAvailable() async {
    try {
      // 简单检查配置是否完整
      return config.appKey.isNotEmpty && config.secretKey.isNotEmpty;
    } catch (e) {
      log('腾讯OCR不可用: $e');
      return false;
    }
  }

  /// 生成腾讯云签名
  String _generateSignature(
    String secretId,
    String secretKey,
    int timestamp,
    String payload,
  ) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000).toUtc();
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    // 腾讯云TC3-HMAC-SHA256签名算法
    // 这里简化实现，实际使用需要完整的HMAC-SHA256签名
    return 'TC3-HMAC-SHA256 Credential=$secretId/$dateStr/ocr/tc3_request, SignedHeaders=content-type;host, Signature=example_signature';
  }

  /// 解析腾讯API响应
  OCRResult _parseResponse(Map<String, dynamic> data) {
    final textDetections = data['Response']?['TextDetections'] as List? ?? [];

    final textBlocks = textDetections.map((detection) {
      return TextBlock(
        text: detection['DetectedText'] ?? '',
        confidence: (detection['Confidence'] ?? 90) / 100.0,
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
