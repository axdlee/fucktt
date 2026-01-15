/// 图像处理相关异常
library image_exceptions;

/// 图像处理异常
class ImageProcessingException implements Exception {
  final String message;

  ImageProcessingException(this.message);

  @override
  String toString() => 'ImageProcessingException: $message';
}
