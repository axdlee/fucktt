// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:typed_data';
import 'local_ocr_models.dart';

/// 本地OCR引擎抽象基类
abstract class LocalOCREngineBase {
  /// 引擎类型
  LocalOCREngine get engineType;

  /// 初始化引擎
  Future<void> initialize();

  /// 执行OCR识别
  Future<LocalOCRResult> recognize(Uint8List imageData);

  /// 获取支持的语言列表
  List<String> get supportedLanguages;

  /// 获取估计内存使用量（MB）
  double get estimatedMemoryUsage;
}
