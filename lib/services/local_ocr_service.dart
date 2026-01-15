// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// 本地离线OCR服务模块
///
/// 提供多种本地OCR引擎支持，无需网络连接
library;

// 导出主服务
export 'local_ocr/local_ocr_service.dart';

// 导出模型和类型
export 'local_ocr/local_ocr_models.dart';

// 导出引擎基类和实现
export 'local_ocr/local_ocr_engine_base.dart';
export 'local_ocr/local_ocr_tflite.dart';
export 'local_ocr/local_ocr_paddle.dart';
export 'local_ocr/local_ocr_tesseract.dart';
export 'local_ocr/local_ocr_mlkit.dart';
export 'local_ocr/local_ocr_custom.dart';
