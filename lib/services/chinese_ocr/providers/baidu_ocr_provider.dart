// ignore_for_file: avoid_dynamic_calls
import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../models/ocr_models.dart';
import '../core/ocr_provider_interface.dart';

/// 百度OCR提供商实现
class BaiduOCRProvider implements IOCRProvider {
  final OCRConfig config;
  final Dio _dio;
  String? _cachedAccessToken;
  DateTime? _tokenExpireTime;

  BaiduOCRProvider({
    required this.config,
    Dio? dio,
  }) : _dio = dio ?? Dio();

  @override
  OCRProvider get provider => OCRProvider.baidu;

  @override
  Future<OCRResult> extractText(Uint8List imageData) async {
    final token = await _getAccessToken();
    final base64Image = base64Encode(imageData);

    final response = await _dio.post(
      '${config.endpoint}?access_token=$token',
      data: {
        'image': base64Image,
        'language_type': 'CHN_ENG',
        'detect_direction': 'true',
        'paragraph': 'false',
        'probability': 'true',
      },
      options: Options(
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      ),
    );

    return _parseResponse(response.data);
  }

  @override
  Future<bool> isAvailable() async {
    try {
      await _getAccessToken();
      return true;
    } catch (e) {
      log('百度OCR不可用: $e');
      return false;
    }
  }

  /// 获取百度Access Token（带缓存）
  Future<String> _getAccessToken() async {
    // 检查缓存是否有效
    if (_cachedAccessToken != null && _tokenExpireTime != null) {
      if (DateTime.now().isBefore(_tokenExpireTime!)) {
        return _cachedAccessToken!;
      }
    }

    // 获取新token
    final response = await _dio.post(
      'https://aip.baidubce.com/oauth/2.0/token',
      queryParameters: {
        'grant_type': 'client_credentials',
        'client_id': config.appKey,
        'client_secret': config.secretKey,
      },
    );

    _cachedAccessToken = response.data['access_token'];
    final expiresIn = response.data['expires_in'] as int? ?? 2592000;
    _tokenExpireTime = DateTime.now().add(Duration(seconds: expiresIn - 300));

    return _cachedAccessToken!;
  }

  /// 解析百度API响应
  OCRResult _parseResponse(Map<String, dynamic> data) {
    if (data['error_code'] != null) {
      throw Exception('百度OCR错误: ${data['error_msg']}');
    }

    final words = data['words_result'] as List? ?? [];
    final textBlocks = words.map((word) {
      return TextBlock(
        text: word['words'] ?? '',
        confidence: (word['probability']?['average'] ?? 0.9).toDouble(),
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

    final fullText = words.map((w) => w['words'] ?? '').join('\n');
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
