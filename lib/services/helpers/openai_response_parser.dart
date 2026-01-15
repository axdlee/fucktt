// ignore_for_file: avoid_dynamic_calls
import '../ai_service_interface.dart';

/// OpenAI兼容服务的响应解析器
class OpenAIResponseParser {
  /// 解析响应数据
  static AIResponse parseResponse(
    Map<String, dynamic> data,
    String model,
  ) {
    try {
      final choices = data['choices'] as List?;
      if (choices == null || choices.isEmpty) {
        throw AIServiceException('响应格式错误：缺少choices字段');
      }

      final choice = choices.first;
      final message = choice['message'] as Map<String, dynamic>?;
      if (message == null) {
        throw AIServiceException('响应格式错误：缺少message字段');
      }

      final content = message['content'] as String? ?? '';
      final usage = data['usage'] as Map<String, dynamic>? ?? {};

      return AIResponse(
        content: content,
        modelId: model,
        usage: usage,
        timestamp: DateTime.now(),
        success: true,
        metadata: {
          'finishReason': choice['finish_reason'],
          'rawResponse': data,
        },
      );
    } catch (e) {
      throw AIServiceException('解析响应失败: $e');
    }
  }
}
