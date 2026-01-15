// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// OpenAI兼容服务的请求构建器
class OpenAIRequestBuilder {
  /// 构建聊天请求
  static Map<String, dynamic> buildChatRequest(
    String prompt,
    String model,
    Map<String, dynamic>? parameters,
    Map<String, dynamic> modelConfig,
  ) {
    final messages = [
      {'role': 'user', 'content': prompt},
    ];

    final request = <String, dynamic>{
      'model': model,
      'messages': messages,
      'temperature': 0.7,
      'max_tokens': 2048,
    };

    // 应用自定义参数
    if (parameters != null) {
      request.addAll(parameters);
    }

    // 应用模型特定配置
    if (modelConfig.isNotEmpty) {
      request['temperature'] =
          modelConfig['temperature'] ?? request['temperature'];
      request['max_tokens'] =
          modelConfig['max_tokens'] ?? request['max_tokens'];
      if (modelConfig['top_p'] != null) {
        request['top_p'] = modelConfig['top_p'];
      }
      if (modelConfig['frequency_penalty'] != null) {
        request['frequency_penalty'] = modelConfig['frequency_penalty'];
      }
      if (modelConfig['presence_penalty'] != null) {
        request['presence_penalty'] = modelConfig['presence_penalty'];
      }
      if (modelConfig['parameters'] != null) {
        request.addAll(modelConfig['parameters'] as Map<String, dynamic>);
      }
    }

    return request;
  }
}
