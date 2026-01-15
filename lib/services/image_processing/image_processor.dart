/// 图像处理器 - Facade
///
/// 原始实现已拆分至 lib/services/image_processor/ 目录
/// 此文件保留向后兼容的API
library image_processor;

export '../image_processor/image_processor.dart' show ImageProcessor;
export '../../abstract/i_image_processor.dart'
    show
        ImageProcessStep,
        CompressionFormat,
        ProcessedImageData,
        Size,
        ImageProcessingException;
