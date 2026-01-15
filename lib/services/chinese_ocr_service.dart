// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../models/ocr_models.dart';
import 'chinese_ocr/providers/baidu_ocr_provider.dart';
import 'chinese_ocr/providers/tencent_ocr_provider.dart';
import 'chinese_ocr/providers/aliyun_ocr_provider.dart';
import 'chinese_ocr/providers/iflytek_ocr_provider.dart';
import 'chinese_ocr/providers/local_ocr_provider.dart';

/// 🇨🇳 国产OCR服务编排器
///
/// 统一管理百度、腾讯、阿里云、科大讯飞等OCR服务
/// 支持自动故障转移和提供商切换
class ChineseOCRService {
  static ChineseOCRService? _instance;
  static ChineseOCRService get instance => _instance ??= ChineseOCRService._();

  ChineseOCRService._();

  // Dio 实例用于网络请求
  late final Dio _dio;

  // 当前使用的OCR提供商
  OCRProvider _currentProvider = OCRProvider.baidu;

  // 各提供商实例
  late final BaiduOCRProvider _baiduProvider;
  late final TencentOCRProvider _tencentProvider;
  late final AliyunOCRProvider _aliyunProvider;
  late final IflytekOCRProvider _iflytekProvider;
  late final LocalOCRProvider _localProvider;

  // 各提供商配置
  late final Map<OCRProvider, OCRConfig> _configs;

  // 初始化状态
  bool _isInitialized = false;

  /// 初始化OCR服务
  Future<void> initialize() async {
    if (_isInitialized) {
      log('🇨🇳 国产OCR服务已初始化，跳过');
      return;
    }

    log('🇨🇳 开始初始化国产OCR服务...');

    // 配置 Dio
    _dio = Dio();
    _dio.options.connectTimeout = const Duration(seconds: 15);
    _dio.options.receiveTimeout = const Duration(seconds: 30);

    // 配置各家OCR服务
    _configs = {
      OCRProvider.baidu: const OCRConfig(
        appKey: 'your_baidu_app_key',
        secretKey: 'your_baidu_secret_key',
        endpoint: 'https://aip.baidubce.com/rest/2.0/ocr/v1/general_basic',
      ),
      OCRProvider.tencent: const OCRConfig(
        appKey: 'your_tencent_secret_id',
        secretKey: 'your_tencent_secret_key',
        endpoint: 'https://ocr.tencentcloudapi.com/',
      ),
      OCRProvider.aliyun: const OCRConfig(
        appKey: 'your_aliyun_access_key',
        secretKey: 'your_aliyun_access_secret',
        endpoint: 'https://ocr-api.cn-hangzhou.aliyuncs.com',
      ),
      OCRProvider.iflytek: const OCRConfig(
        appKey: 'your_iflytek_app_id',
        secretKey: 'your_iflytek_api_secret',
        endpoint: 'https://webapi.xfyun.cn/v1/service/v1/ocr/general',
      ),
    };

    // 初始化各提供商
    _baiduProvider =
        BaiduOCRProvider(config: _configs[OCRProvider.baidu]!, dio: _dio);
    _tencentProvider =
        TencentOCRProvider(config: _configs[OCRProvider.tencent]!, dio: _dio);
    _aliyunProvider =
        AliyunOCRProvider(config: _configs[OCRProvider.aliyun]!, dio: _dio);
    _iflytekProvider =
        IflytekOCRProvider(config: _configs[OCRProvider.iflytek]!, dio: _dio);
    _localProvider = LocalOCRProvider();

    _isInitialized = true;
    log('✅ 国产OCR服务初始化成功 (当前提供商: ${_currentProvider.displayName})');
  }

  /// 设置OCR提供商
  void setProvider(OCRProvider provider) {
    _currentProvider = provider;
    log('🔄 切换OCR提供商到: ${provider.displayName}');
  }

  /// 获取当前提供商
  OCRProvider getCurrentProvider() => _currentProvider;

  /// 从图片中提取文本（主入口）
  Future<OCRResult> extractTextFromImage(Uint8List imageData) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      log('🔍 开始OCR识别 (提供商: ${_currentProvider.displayName})');
      return await _executeWithProvider(_currentProvider, imageData);
    } catch (e) {
      log('⚠️ ${_currentProvider.displayName}识别失败: $e');
      log('🔄 尝试故障转移...');
      return await _fallbackOCR(imageData);
    }
  }

  /// 使用指定提供商执行OCR
  Future<OCRResult> _executeWithProvider(
    OCRProvider provider,
    Uint8List imageData,
  ) async {
    switch (provider) {
      case OCRProvider.baidu:
        return await _baiduProvider.extractText(imageData);
      case OCRProvider.tencent:
        return await _tencentProvider.extractText(imageData);
      case OCRProvider.aliyun:
        return await _aliyunProvider.extractText(imageData);
      case OCRProvider.iflytek:
        return await _iflytekProvider.extractText(imageData);
      case OCRProvider.local:
        return await _localProvider.extractText(imageData);
    }
  }

  /// 故障转移策略
  Future<OCRResult> _fallbackOCR(Uint8List imageData) async {
    // 故障转移顺序（排除当前提供商）
    final fallbackOrder = [
      OCRProvider.baidu,
      OCRProvider.aliyun,
      OCRProvider.tencent,
      OCRProvider.iflytek,
      OCRProvider.local,
    ];

    for (final provider in fallbackOrder) {
      if (provider == _currentProvider) {
        continue;
      }

      try {
        log('🔄 尝试故障转移到: ${provider.displayName}');
        final result = await _executeWithProvider(provider, imageData);

        // 如果成功，切换到这个提供商
        _currentProvider = provider;
        log('✅ 成功切换到: ${provider.displayName}');

        return result;
      } catch (e) {
        log('❌ ${provider.displayName} 也失败了: $e');
        continue;
      }
    }

    throw Exception('所有OCR提供商都无法使用');
  }

  /// 配置提供商的API密钥
  void configureProvider(OCRProvider provider, OCRConfig config) {
    _configs[provider] = config;
    log('✅ 已配置 ${provider.displayName}');

    // 重新初始化对应的提供商
    _reinitializeProvider(provider);
  }

  /// 重新初始化提供商
  void _reinitializeProvider(OCRProvider provider) {
    switch (provider) {
      case OCRProvider.baidu:
        _baiduProvider =
            BaiduOCRProvider(config: _configs[provider]!, dio: _dio);
        break;
      case OCRProvider.tencent:
        _tencentProvider =
            TencentOCRProvider(config: _configs[provider]!, dio: _dio);
        break;
      case OCRProvider.aliyun:
        _aliyunProvider =
            AliyunOCRProvider(config: _configs[provider]!, dio: _dio);
        break;
      case OCRProvider.iflytek:
        _iflytekProvider =
            IflytekOCRProvider(config: _configs[provider]!, dio: _dio);
        break;
      case OCRProvider.local:
        // 本地提供商无需配置
        break;
    }
  }

  /// 测试指定提供商是否可用
  Future<bool> testProvider(OCRProvider provider) async {
    try {
      switch (provider) {
        case OCRProvider.baidu:
          return await _baiduProvider.isAvailable();
        case OCRProvider.tencent:
          return await _tencentProvider.isAvailable();
        case OCRProvider.aliyun:
          return await _aliyunProvider.isAvailable();
        case OCRProvider.iflytek:
          return await _iflytekProvider.isAvailable();
        case OCRProvider.local:
          return await _localProvider.isAvailable();
      }
    } catch (e) {
      log('❌ 测试 ${provider.displayName} 失败: $e');
      return false;
    }
  }

  /// 获取所有提供商的状态
  Future<Map<OCRProvider, bool>> getProvidersStatus() async {
    final status = <OCRProvider, bool>{};

    for (final provider in OCRProvider.values) {
      status[provider] = await testProvider(provider);
    }

    return status;
  }

  /// 获取服务统计信息
  Map<String, dynamic> getStats() {
    return {
      'currentProvider': _currentProvider.displayName,
      'isInitialized': _isInitialized,
      'availableProviders': OCRProvider.values.length,
    };
  }
}
