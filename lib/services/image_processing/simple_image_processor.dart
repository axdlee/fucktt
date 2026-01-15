// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:typed_data';
import '../../utils/image_processor.dart';

/// 图像处理服务包装器 - 简单实现
class SimpleImageProcessor {
  final ImageProcessor _processor;

  SimpleImageProcessor(this._processor);

  Future<Uint8List> processImage(Uint8List imageData) async {
    return await _processor.preprocessImage(imageData);
  }

  void dispose() async {
    // 服务由外部管理，无需清理
  }
}
