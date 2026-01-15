// ignore_for_file: avoid_dynamic_calls
// ignore_for_file: prefer_const_declarations
import 'dart:convert';
import 'dart:developer';
import 'dart:async';
import 'package:dio/dio.dart';
import '../models/ai_provider_model.dart';
import 'ai_service_interface.dart';
import 'helpers/openai_request_builder.dart';
import 'helpers/openai_response_parser.dart';
import 'helpers/openai_error_handler.dart';

/// OpenAI兼容的AI服务实现
/// 支持OpenAI、DeepSeek、通义千问等兼容OpenAI API格式的服务
class OpenAICompatibleService implements AIService {
  final AIProviderModel _provider;
  final Dio _dio;

  OpenAICompatibleService(this._provider) : _dio = Dio() {
    _configureClient();
  }

  @override
  AIProviderModel get provider => _provider;

  void _configureClient() {
    _dio.options.baseUrl = _provider.baseUrl;
    _dio.options.headers.addAll({
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${_provider.apiKey}',
      ..._provider.headers,
    });

    // 设置超时时间
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 120);

    // 添加拦截器用于日志和错误处理
    _dio.interceptors.add(LogInterceptor(
      requestBody: false, // 避免记录敏感信息
      responseBody: false,
    ));
  }

  @override
  Future<bool> checkAvailability() async {
    try {
      final response = await _dio.get('/models');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<AIResponse> chat({
    required String prompt,
    String? modelId,
    Map<String, dynamic>? parameters,
  }) async {
    try {
      final model = modelId ?? _getDefaultModel();
      final request = _buildChatRequest(prompt, model, parameters);

      // 调试日志：打印请求信息
      log('🚀 AI请求: ${_provider.name}');
      log('🎯 模型: $model');
      log('📦 请求URL: ${_provider.baseUrl}/chat/completions');

      final response = await _dio.post('/chat/completions', data: request);

      if (response.statusCode == 200) {
        final result = _parseResponse(response.data, model);
        log('🎯 响应内容: ${result.content}');
        log('✅ AI响应成功: ${result.content.length}字符');
        return result;
      } else {
        throw AIServiceException(
          'API请求失败: ${response.statusCode}',
          code: response.statusCode.toString(),
        );
      }
    } on DioException catch (e) {
      log('❌ AI请求失败: ${_handleDioError(e)}');
      if (e.response?.data != null) {
        log('❌ 错误响应: ${e.response!.data}');
      }
      throw AIServiceException(
        _handleDioError(e),
        code: e.response?.statusCode.toString(),
      );
    } catch (e) {
      log('❌ AI请求异常: $e');
      throw AIServiceException('请求失败: $e');
    }
  }

  @override
  Stream<String> chatStream({
    required String prompt,
    String? modelId,
    Map<String, dynamic>? parameters,
  }) async* {
    try {
      final model = modelId ?? _getDefaultModel();
      final request = _buildChatRequest(prompt, model, parameters);
      request['stream'] = true;

      final response = await _dio.post<ResponseBody>(
        '/chat/completions',
        data: request,
        options: Options(responseType: ResponseType.stream),
      );

      if (response.statusCode == 200 && response.data != null) {
        final stream = response.data!.stream.map((event) => event as List<int>);
        await for (final chunk in stream.transform(utf8.decoder)) {
          final lines = chunk.split('\n');
          for (final line in lines) {
            if (line.startsWith('data: ')) {
              final data = line.substring(6).trim();
              if (data == '[DONE]') return;

              try {
                final json = jsonDecode(data);
                final delta = json['choices']?[0]?['delta'];
                if (delta != null && delta['content'] != null) {
                  yield delta['content'] as String;
                }
              } catch (e) {
                // 忽略解析错误的行
                continue;
              }
            }
          }
        }
      }
    } on DioException catch (e) {
      throw AIServiceException(_handleDioError(e));
    } catch (e) {
      throw AIServiceException('流式请求失败: $e');
    }
  }

  @override
  Future<List<ModelConfig>> getAvailableModels() async {
    try {
      final response = await _dio.get('/models');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['data'] is List) {
          return (data['data'] as List).map((model) {
            return ModelConfig(
              modelId: model['id'] as String,
              displayName: model['id'] as String,
              description: model['object'] as String?,
            );
          }).toList();
        }
      }

      // 如果API不支持获取模型列表，返回预配置的模型
      return _provider.supportedModels;
    } catch (e) {
      // 返回预配置的模型作为后备
      return _provider.supportedModels;
    }
  }

  @override
  Future<bool> validateConfiguration() async {
    try {
      // 发送一个简单的测试请求
      final testPrompt = '测试连接，请回复"连接成功"';
      final response = await chat(prompt: testPrompt);
      return response.success && response.content.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  String _getDefaultModel() {
    // 优先使用配置的模型
    if (_provider.supportedModels.isNotEmpty) {
      return _provider.supportedModels.first.modelId;
    }

    // 根据服务商返回默认模型
    final providerName = _provider.name.toLowerCase();
    final baseUrl = _provider.baseUrl.toLowerCase();

    // SiliconFlow服务识别
    if (providerName.contains('siliconflow') ||
        baseUrl.contains('siliconflow')) {
      return 'deepseek-ai/DeepSeek-V2.5';
    }

    switch (providerName) {
      case 'openai':
        return 'gpt-3.5-turbo';
      case 'deepseek':
        return 'deepseek-chat';
      case 'alibaba':
      case 'qwen':
        return 'qwen-turbo';
      case 'baidu':
        return 'ernie-bot-turbo';
      case 'anthropic':
        return 'claude-3-haiku-20240307';
      case 'google':
        return 'gemini-pro';
      default:
        // 检查其他服务的URL标识
        if (baseUrl.contains('openai')) {
          return 'gpt-3.5-turbo';
        } else if (baseUrl.contains('deepseek')) {
          return 'deepseek-chat';
        } else if (baseUrl.contains('anthropic')) {
          return 'claude-3-haiku-20240307';
        }

        // 最后的兜底策略：不返回"default"，而是常见模型
        return 'gpt-3.5-turbo';
    }
  }

  Map<String, dynamic> _buildChatRequest(
    String prompt,
    String model,
    Map<String, dynamic>? parameters,
  ) {
    final modelConfig =
        _provider.supportedModels.cast<ModelConfig?>().firstWhere(
              (config) => config?.modelId == model,
              orElse: () => null,
            );

    final Map<String, dynamic> config = {};
    if (modelConfig != null) {
      config['temperature'] = modelConfig.temperature;
      config['max_tokens'] = modelConfig.maxTokens;
      if (modelConfig.topP != null) {
        config['top_p'] = modelConfig.topP;
      }
      if (modelConfig.frequencyPenalty != null) {
        config['frequency_penalty'] = modelConfig.frequencyPenalty;
      }
      if (modelConfig.presencePenalty != null) {
        config['presence_penalty'] = modelConfig.presencePenalty;
      }
      config['parameters'] = modelConfig.parameters;
    }

    return OpenAIRequestBuilder.buildChatRequest(
      prompt,
      model,
      parameters,
      config,
    );
  }

  AIResponse _parseResponse(Map<String, dynamic> data, String model) {
    return OpenAIResponseParser.parseResponse(data, model);
  }

  String _handleDioError(DioException e) {
    return OpenAIErrorHandler.handleDioError(e);
  }

  void dispose() {
    _dio.close();
  }
}
