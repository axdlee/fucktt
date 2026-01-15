// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: unnecessary_library_name
// ignore_for_file: prefer_const_declarations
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
