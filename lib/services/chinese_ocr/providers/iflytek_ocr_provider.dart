// ignore_for_file: avoid_dynamic_calls
import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:crypto/crypto.dart';
import '../../../models/ocr_models.dart';
import '../core/ocr_provider_interface.dart';

/// 科大讯飞OCR提供商实现
class IflytekOCRProvider implements IOCRProvider {
  final OCRConfig config;
  final Dio _dio;

  IflytekOCRProvider({
    required this.config,
    Dio? dio,
  }) : _dio = dio ?? Dio();

  @override
  OCRProvider get provider => OCRProvider.iflytek;

  @override
  Future<OCRResult> extractText(Uint8List imageData) async {
    final base64Image = base64Encode(imageData);
    final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final nonce = math.Random().nextInt(999999);

    final signature = _generateSignature(
      config.appKey,
      config.secretKey,
      timestamp,
      nonce,
    );

    final response = await _dio.post(
      config.endpoint,
      data: {
        'image': base64Image,
        'language': 'zh_cn|en',
        'location': 'true',
      },
      options: Options(
        headers: {
          'X-Appid': config.appKey,
          'X-CurTime': timestamp.toString(),
          'X-Param': base64Encode(utf8.encode(json.encode({
            'language': 'zh_cn|en',
            'location': 'true',
          }))),
          'X-CheckSum': signature,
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
      log('讯飞OCR不可用: $e');
      return false;
    }
  }

  /// 生成讯飞签名
  String _generateSignature(
    String appId,
    String apiSecret,
    int timestamp,
    int nonce,
  ) {
    final checkSum =
        md5.convert(utf8.encode('$appId$timestamp$nonce$apiSecret')).toString();
    return checkSum;
  }

  /// 解析讯飞API响应
  OCRResult _parseResponse(Map<String, dynamic> data) {
    final result = data['data']?['result'] as List? ?? [];

    final textBlocks = result.map((item) {
      return TextBlock(
        text: item['text'] ?? '',
        confidence: 0.9, // 讯飞默认置信度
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
