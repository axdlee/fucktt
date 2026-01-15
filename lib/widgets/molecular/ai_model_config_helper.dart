// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';

import '../../models/ai_provider_model.dart';

/// AI服务模型配置工具类
class AIModelConfigHelper {
  /// 获取有效的模型配置
  static List<ModelConfig> getEffectiveSupportedModels({
    required String? selectedModelId,
    required List<ModelConfig> availableModels,
    required String selectedProvider,
    required String baseUrl,
    required double temperature,
    required int maxTokens,
    required double? topP,
    required double? frequencyPenalty,
    required double? presencePenalty,
    required List<ModelConfig> Function() getDefaultModels,
  }) {
    ModelConfig modelConfig;

    // 1. 如果用户选择了具体模型，优先使用
    if (selectedModelId != null) {
      final selectedModel = availableModels
          .where((m) => m.modelId == selectedModelId)
          .firstOrNull;

      if (selectedModel != null) {
        modelConfig = selectedModel.copyWith(
          temperature: temperature,
          maxTokens: maxTokens,
          topP: topP,
          frequencyPenalty: frequencyPenalty,
          presencePenalty: presencePenalty,
        );
      } else {
        // 如果选中的模型不在列表中，创建一个新的
        modelConfig = ModelConfig(
          modelId: selectedModelId,
          displayName: selectedModelId,
          temperature: temperature,
          maxTokens: maxTokens,
          topP: topP,
          frequencyPenalty: frequencyPenalty,
          presencePenalty: presencePenalty,
        );
      }
    }
    // 2. 如果有从 API 获取的模型列表，选择第一个适合的模型
    else if (availableModels.isNotEmpty) {
      ModelConfig baseModel;
      // 对于 SiliconFlow，优先选择 DeepSeek 模型
      if (selectedProvider == 'siliconflow' ||
          baseUrl.toLowerCase().contains('siliconflow')) {
        final deepseekModel = availableModels
            .where((m) => m.modelId.toLowerCase().contains('deepseek'))
            .firstOrNull;
        if (deepseekModel != null) {
          log('🎯 为 SiliconFlow 自动选择模型: ${deepseekModel.modelId}');
          baseModel = deepseekModel;
        } else {
          baseModel = availableModels.first;
        }
      } else {
        // 否则选择第一个可用模型
        log('🎯 自动选择第一个模型: ${availableModels.first.modelId}');
        baseModel = availableModels.first;
      }

      modelConfig = baseModel.copyWith(
        temperature: temperature,
        maxTokens: maxTokens,
        topP: topP,
        frequencyPenalty: frequencyPenalty,
        presencePenalty: presencePenalty,
      );
    }
    // 3. 如果没有获取到模型，使用默认配置
    else {
      final defaultModels = getDefaultModels();
      modelConfig = defaultModels.first.copyWith(
        temperature: temperature,
        maxTokens: maxTokens,
        topP: topP,
        frequencyPenalty: frequencyPenalty,
        presencePenalty: presencePenalty,
      );
    }

    return [modelConfig];
  }
}
