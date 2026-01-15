// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:async';
import 'dart:typed_data';
import '../../abstract/ocr_service.dart';

/// 图像处理接口
abstract class ImageProcessor {
  /// 识别图片中的文本
  Future<OcrResult?> extractText(Uint8List imageData);

  /// 批量识别图片中的文本
  Future<List<OcrResult>> extractTexts(List<Uint8List> images);

  /// 清理文本
  String cleanText(String text);
}
