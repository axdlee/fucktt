// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:async';
import 'dart:typed_data';

/// 基础图像处理器
///
/// 提供基本的OCR识别功能
abstract class IImageProcessor {
  /// 识别单张图片中的文本
  Future<String?> extractText(Uint8List imageData);

  /// 批量识别
  Future<List<String>> extractTexts(List<Uint8List> images);

  /// 清理文本
  String cleanText(String text);
}
