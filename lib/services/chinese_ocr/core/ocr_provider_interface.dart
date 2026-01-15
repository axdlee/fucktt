// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:typed_data';
import '../../../models/ocr_models.dart';

/// OCR提供商抽象接口
/// 所有OCR提供商实现必须遵循此接口
abstract class IOCRProvider {
  /// 提供商类型
  OCRProvider get provider;

  /// 从图片中提取文本
  ///
  /// [imageData] 图片字节数据
  /// 返回 OCR识别结果
  Future<OCRResult> extractText(Uint8List imageData);

  /// 检查提供商是否可用
  ///
  /// 返回 true表示提供商已正确配置且可用
  Future<bool> isAvailable();
}
