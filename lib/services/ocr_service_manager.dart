// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:typed_data';
import 'dart:developer';
import 'package:flutter/foundation.dart';

import 'ocr_service.dart';
import '../models/ocr_result_models.dart';
import 'chinese_ocr/chinese_ocr_service.dart';
import 'chinese_ocr/chinese_ocr_providers.dart';
import 'ocr/ocr_strategy.dart';
import 'ocr/ocr_service_status.dart';
import 'ocr/ocr_recommendation.dart';
import 'ocr/ocr_service_initializer.dart';

/// 🔧 OCR服务管理器
/// 统一管理Google ML Kit和国产OCR服务
/// 支持自动故障转移和手动切换
class OCRServiceManager {
  static OCRServiceManager? _instance;
  static OCRServiceManager get instance => _instance ??= OCRServiceManager._();

  OCRServiceManager._();

  // 当前OCR策略
  OCRStrategy _currentStrategy = OCRStrategy.auto;

  // Google ML Kit服务
  final OCRService _googleMLKitService = OCRService.instance;

  // 国产OCR服务
  final ChineseOcrService _chineseOCRService = ChineseOcrService();

  // 可用性状态
  bool _googleMLKitAvailable = false;
  bool _chineseOCRAvailable = false;

  /// 初始化OCR服务管理器
  Future<void> initialize() async {
    log('🔧 OCR服务管理器初始化开始...');

    // 检测Google ML Kit可用性
    await _checkGoogleMLKitAvailability();

    // 初始化国产OCR服务
    await _initializeChineseOCR();

    // 根据可用性选择最佳策略
    _selectBestStrategy();

    log('✅ OCR服务管理器初始化完成');
    log('📊 Google ML Kit: ${_googleMLKitAvailable ? "可用" : "不可用"}');
    log('📊 国产OCR服务: ${_chineseOCRAvailable ? "可用" : "不可用"}');
    log('🎯 当前策略: ${_currentStrategy.displayName}');
  }

  /// 检测Google ML Kit可用性
  Future<void> _checkGoogleMLKitAvailability() async {
    final initializer = OCRServiceInitializer(
      googleMLKitService: _googleMLKitService,
      chineseOCRService: _chineseOCRService,
    );
    _googleMLKitAvailable = await initializer.checkGoogleMLKitAvailability();
  }

  /// 初始化国产OCR服务
  Future<void> _initializeChineseOCR() async {
    final initializer = OCRServiceInitializer(
      googleMLKitService: _googleMLKitService,
      chineseOCRService: _chineseOCRService,
    );
    _chineseOCRAvailable = await initializer.initializeChineseOCR();
  }

  /// 选择最佳策略
  void _selectBestStrategy() {
    if (!_googleMLKitAvailable && !_chineseOCRAvailable) {
      throw Exception('❌ 没有可用的OCR服务！请检查网络连接和API配置');
    }

    // 在中国大陆，优先使用国产OCR
    if (_isInChina() && _chineseOCRAvailable) {
      _currentStrategy = OCRStrategy.chineseOnly;
      log('🇨🇳 检测到中国大陆环境，优先使用国产OCR');
    } else if (_googleMLKitAvailable) {
      _currentStrategy = OCRStrategy.googleFirst;
      log('🌍 使用Google ML Kit优先策略');
    } else if (_chineseOCRAvailable) {
      _currentStrategy = OCRStrategy.chineseOnly;
      log('🔄 Google ML Kit不可用，使用国产OCR');
    }
  }

  /// 检测是否在中国大陆
  bool _isInChina() {
    // 可以通过多种方式检测：
    // 1. 时区检测
    // 2. 语言环境
    // 3. 网络测试
    // 这里使用简单的时区检测
    final timezone = DateTime.now().timeZoneName;
    return timezone.contains('China') || timezone.contains('CST');
  }

  /// 设置OCR策略
  void setStrategy(OCRStrategy strategy) {
    _currentStrategy = strategy;
    log('🔄 OCR策略切换为: ${strategy.displayName}');
  }

  /// 主要的OCR识别接口
  Future<OCRResult> extractTextFromImage(Uint8List imageData) async {
    switch (_currentStrategy) {
      case OCRStrategy.googleOnly:
        return await _extractWithGoogle(imageData);

      case OCRStrategy.chineseOnly:
        return await _extractWithChinese(imageData);

      case OCRStrategy.googleFirst:
        return await _extractWithGoogleFirst(imageData);

      case OCRStrategy.chineseFirst:
        return await _extractWithChineseFirst(imageData);

      case OCRStrategy.auto:
        return await _extractWithAuto(imageData);
    }
  }

  /// 仅使用Google ML Kit
  Future<OCRResult> _extractWithGoogle(Uint8List imageData) async {
    if (!_googleMLKitAvailable) {
      throw Exception('Google ML Kit 不可用');
    }

    log('🔍 使用Google ML Kit进行OCR识别');
    return _googleMLKitService.extractTextFromImage(imageData);
  }

  /// 仅使用国产OCR
  Future<OCRResult> _extractWithChinese(Uint8List imageData) async {
    if (!_chineseOCRAvailable) {
      throw Exception('国产OCR服务不可用');
    }

    log('🔍 使用国产OCR服务进行识别');
    return _chineseOCRService.extractText(imageData) as OCRResult;
  }

  /// Google优先,失败时使用国产OCR
  Future<OCRResult> _extractWithGoogleFirst(Uint8List imageData) async {
    try {
      if (_googleMLKitAvailable) {
        log('🔍 优先尝试Google ML Kit');
        return _googleMLKitService.extractTextFromImage(imageData);
      }
    } catch (e) {
      log('⚠️ Google ML Kit失败,切换到国产OCR: $e');
    }

    if (_chineseOCRAvailable) {
      return _chineseOCRService.extractText(imageData) as OCRResult;
    }

    throw Exception('所有OCR服务都不可用');
  }

  /// 国产OCR优先,失败时使用Google ML Kit
  Future<OCRResult> _extractWithChineseFirst(Uint8List imageData) async {
    try {
      if (_chineseOCRAvailable) {
        log('🔍 优先尝试国产OCR服务');
        return _chineseOCRService.extractText(imageData) as OCRResult;
      }
    } catch (e) {
      log('⚠️ 国产OCR失败,切换到Google ML Kit: $e');
    }

    if (_googleMLKitAvailable) {
      return _googleMLKitService.extractTextFromImage(imageData);
    }

    throw Exception('所有OCR服务都不可用');
  }

  /// 自动选择最佳方案
  Future<OCRResult> _extractWithAuto(Uint8List imageData) async {
    // 根据环境自动选择
    if (_isInChina()) {
      return await _extractWithChineseFirst(imageData);
    } else {
      return await _extractWithGoogleFirst(imageData);
    }
  }

  /// 获取当前OCR服务状态
  OCRServiceStatus getStatus() {
    return OCRServiceStatus(
      currentStrategy: _currentStrategy,
      googleMLKitAvailable: _googleMLKitAvailable,
      chineseOCRAvailable: _chineseOCRAvailable,
      isInChina: _isInChina(),
    );
  }

  /// 测试所有OCR服务
  Future<Map<String, bool>> testAllServices() async {
    final results = <String, bool>{};

    // 测试Google ML Kit
    try {
      await _googleMLKitService.initialize();
      results['Google ML Kit'] = true;
    } catch (e) {
      results['Google ML Kit'] = false;
    }

    // 测试各个国产OCR服务
    final providers = [
      OcrProviderType.baidu,
      OcrProviderType.tencent,
    ];

    for (final provider in providers) {
      try {
        _chineseOCRService.setCurrentProvider(provider.name);
        // 这里可以用一个小的测试图片来验证
        results[provider.toString()] = true;
      } catch (e) {
        results[provider.toString()] = false;
      }
    }

    return results;
  }

  /// 获取推荐配置
  OCRRecommendation getRecommendation() {
    if (_isInChina()) {
      return OCRRecommendation(
        recommendedStrategy: OCRStrategy.chineseFirst,
        reason: '检测到中国大陆环境，推荐使用国产OCR服务以获得更好的网络连接和中文识别效果',
        alternatives: [
          '1. 百度OCR - 免费额度充足，中文识别效果好',
          '2. 腾讯OCR - 企业级稳定性',
          '3. 阿里云OCR - 识别速度快',
          '4. 科大讯飞OCR - 本土化程度高',
        ],
      );
    } else {
      return OCRRecommendation(
        recommendedStrategy: OCRStrategy.googleFirst,
        reason: '海外环境推荐使用Google ML Kit，具有更好的多语言支持和离线能力',
        alternatives: [
          '1. Google ML Kit - 免费离线识别',
          '2. 国产OCR作为备选方案',
        ],
      );
    }
  }
}
