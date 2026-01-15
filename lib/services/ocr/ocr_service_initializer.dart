// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';
import '../ocr_service.dart';
import '../chinese_ocr/chinese_ocr_service.dart';

/// OCR服务初始化器
class OCRServiceInitializer {
  final OCRService _googleMLKitService;
  final ChineseOcrService _chineseOCRService;

  OCRServiceInitializer({
    required OCRService googleMLKitService,
    required ChineseOcrService chineseOCRService,
  })  : _googleMLKitService = googleMLKitService,
        _chineseOCRService = chineseOCRService;

  /// 检测Google ML Kit可用性
  Future<bool> checkGoogleMLKitAvailability() async {
    try {
      await _googleMLKitService.initialize();
      log('✅ Google ML Kit 可用');
      return true;
    } catch (e) {
      log('❌ Google ML Kit 不可用: $e');

      // 常见的Google ML Kit问题诊断
      if (e.toString().contains('Google Play')) {
        log('💡 建议: 设备缺少Google Play服务，推荐使用国产OCR');
      } else if (e.toString().contains('network') ||
          e.toString().contains('timeout')) {
        log('💡 建议: 网络连接问题，可能需要科学上网或使用国产OCR');
      } else if (e.toString().contains('model')) {
        log('💡 建议: ML Kit模型下载失败，建议使用国产OCR');
      }
      return false;
    }
  }

  /// 初始化国产OCR服务
  Future<bool> initializeChineseOCR() async {
    try {
      await _chineseOCRService.initialize();
      log('✅ 国产OCR服务 可用');
      return true;
    } catch (e) {
      log('❌ 国产OCR服务 不可用: $e');
      return false;
    }
  }
}
