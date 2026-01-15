// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';

import '../../models/ai_provider_model.dart';
import '../../services/openai_compatible_service.dart';

/// AI服务管理工具类
class AIProviderServiceHelper {
  /// 加载可用模型列表
  static Future<List<ModelConfig>> loadAvailableModels({
    required String apiKey,
    required String baseUrl,
    required String selectedProvider,
  }) async {
    try {
      final tempProvider = AIProviderModel(
        id: 'temp_${DateTime.now().microsecondsSinceEpoch}',
        name: selectedProvider,
        displayName: 'Temporary Provider',
        baseUrl: baseUrl,
        apiKey: apiKey,
        enabled: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final tempService = OpenAICompatibleService(tempProvider);

      log('🔍 开始获取模型列表: ${tempProvider.baseUrl}');
      final models = await tempService.getAvailableModels();
      log('✅ 成功获取${models.length}个模型');

      // 清理临时服务
      tempService.dispose();

      return models;
    } catch (e) {
      log('❌ 获取模型列表失败: $e');
      rethrow;
    }
  }

  /// 获取服务商的默认模型配置
  static List<ModelConfig> getDefaultModelsForProvider({
    required String selectedProvider,
    required String baseUrl,
  }) {
    final providerName = selectedProvider.toLowerCase();

    if (baseUrl.contains('siliconflow') || providerName == 'siliconflow') {
      return [
        ModelConfig(
          modelId: 'deepseek-ai/DeepSeek-V2.5',
          displayName: 'DeepSeek-V2.5',
          description: '深度求索最新模型，综合能力强',
        )
      ];
    } else if (providerName == 'openai' || baseUrl.contains('openai')) {
      return [
        ModelConfig(
          modelId: 'gpt-3.5-turbo',
          displayName: 'GPT-3.5 Turbo',
          description: 'OpenAI经典模型，速度快',
        )
      ];
    } else if (providerName == 'deepseek' || baseUrl.contains('deepseek')) {
      return [
        ModelConfig(
          modelId: 'deepseek-chat',
          displayName: 'DeepSeek Chat',
          description: 'DeepSeek对话模型',
        )
      ];
    }

    // 通用默认
    return [
      ModelConfig(
        modelId: 'gpt-3.5-turbo',
        displayName: '默认模型',
        description: '服务商默认AI模型',
      )
    ];
  }
}
