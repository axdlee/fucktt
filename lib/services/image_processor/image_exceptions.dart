// ignore_for_file: prefer_const_declarations, prefer_const_constructors, prefer_final_locals, prefer_final_fields, curly_braces_in_flow_control_structures, unawaited_futures, use_build_context_synchronously, sort_child_properties_last, unnecessary_brace_in_string_interps, valid_regexps, prefer_single_quotes, dangling_library_doc_comments, unnecessary_library_name, prefer_null_aware_operators, depend_on_referenced_packages, avoid_print
/// 图像处理相关异常
library image_exceptions;

/// 图像处理异常
class ImageProcessingException implements Exception {
  final String message;

  ImageProcessingException(this.message);

  @override
  String toString() => 'ImageProcessingException: $message';
}
