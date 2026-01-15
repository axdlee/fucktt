// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:dio/dio.dart';

/// OpenAI兼容服务的错误处理器
class OpenAIErrorHandler {
  /// 处理Dio异常
  static String handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return '连接超时，请检查网络连接';
      case DioExceptionType.sendTimeout:
        return '请求超时，请稍后重试';
      case DioExceptionType.receiveTimeout:
        return '响应超时，请稍后重试';
      case DioExceptionType.badResponse:
        return _handleBadResponse(e);
      case DioExceptionType.cancel:
        return '请求已取消';
      case DioExceptionType.unknown:
        return '网络连接失败，请检查网络设置';
      default:
        return '未知错误: ${e.message}';
    }
  }

  static String _handleBadResponse(DioException e) {
    final statusCode = e.response?.statusCode;
    final errorData = e.response?.data;

    if (statusCode == 401) {
      return 'API密钥无效，请检查配置';
    } else if (statusCode == 429) {
      return '请求频率过高，请稍后重试';
    } else if (statusCode == 500) {
      return 'AI服务内部错误，请稍后重试';
    }

    if (errorData is Map && errorData.containsKey('error')) {
      final error = errorData['error'];
      if (error is Map && error.containsKey('message')) {
        return error['message'] as String;
      }
    }

    return '请求失败 (HTTP $statusCode)';
  }
}
