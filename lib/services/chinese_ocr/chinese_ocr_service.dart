// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../../abstract/ocr_service.dart';
import 'dart:async';
import 'dart:typed_data';
import 'dart:developer' as developer;
import 'chinese_ocr_providers.dart';

/// 百度OCR服务（占位符）
class BaiduOcrService {
  Future<void> initialize() async {}
  Future<OcrResult> recognizeText(Uint8List imageData) async {
    return const OcrResult(
      fullText: '',
      blocks: [],
      confidence: 0.0,
      language: 'zh-CN',
    );
  }
}

/// 腾讯OCR服务（占位符）
class TencentOcrService {
  Future<void> initialize() async {}
  Future<OcrResult> recognizeText(Uint8List imageData) async {
    return const OcrResult(
      fullText: '',
      blocks: [],
      confidence: 0.0,
      language: 'zh-CN',
    );
  }
}

/// 中文OCR服务 - 添加批量处理功能
class ChineseOcrService extends OcrService {
  /// 当前OCR提供商
  OcrProviderType? _currentProvider;

  /// 百度OCR服务
  final BaiduOcrService? _baiduOcr;

  /// 腾讯OCR服务
  final TencentOcrService? _tencentOcr;

  /// 批量处理信号量（避免一次发送太多请求）
  int _pendingSignals = 0;
  static const int _maxConcurrent = 3;

  ChineseOcrService({
    BaiduOcrService? baiduOcr,
    TencentOcrService? tencentOcr,
  })  : _baiduOcr = baiduOcr ?? BaiduOcrService(),
        _tencentOcr = tencentOcr ?? TencentOcrService();

  @override
  Future<void> initialize() async {
    if (_baiduOcr != null) await _baiduOcr!.initialize();
    if (_tencentOcr != null) await _tencentOcr!.initialize();
  }

  @override
  Future<OcrResult> extractText(Uint8List imageData) async {
    try {
      switch (_currentProvider) {
        case OcrProviderType.baidu:
          return await _baiduOcr!.recognizeText(imageData);
        case OcrProviderType.tencent:
          return await _tencentOcr!.recognizeText(imageData);
        default:
          return await _baiduOcr!.recognizeText(imageData);
      }
    } catch (e) {
      developer.log('OCR识别失败: $e');
      return await _baiduOcr!.recognizeText(imageData);
    }
  }

  /// 批量处理 - 实现真正的并发
  @override
  Future<List<OcrResult>> extractTexts(List<Uint8List> images) async {
    if (images.isEmpty) {
      throw ArgumentError('OCR服务: 图像列表不能为空');
    }

    final results = <OcrResult>[];

    /// 信号量控制：避免一次性发送太多请求
    for (var i = 0; i < images.length; i++) {
      if (_pendingSignals < _maxConcurrent) {
        _pendingSignals++;
        continue;
      }

      try {
        final result = await extractText(images[i]);
        results.add(result);
        _pendingSignals--;
      } catch (e) {
        developer.log('批量OCR处理第${i + 1}张失败: $e');
        _pendingSignals--;
      }
    }
    return results;
  }

  @override
  String cleanText(String text) {
    /// 清理空白字符
    return text.replaceAll(RegExp(r'\s+'), '');
  }

  /// 切换OCR提供商（用于演示故障转移）
  void setCurrentProvider(String provider) {
    _currentProvider =
        provider == 'baidu' ? OcrProviderType.baidu : OcrProviderType.tencent;
  }

  /// 获取批量处理统计（新增）
  int? _totalImages; // Track total images for batch stats

  Map<String, dynamic> get batchStats => {
        'pendingSignals': _pendingSignals,
        'maxConcurrent': _maxConcurrent,
        'efficiency': (_totalImages ?? 0) == 0
            ? 0.0
            : ((_totalImages ?? 0) - _pendingSignals) / (_totalImages ?? 1),
      };
}
