// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';

import '../../models/ai_provider_model.dart';
import '../../constants/app_constants.dart';

/// AI服务对话框初始化助手
class AIProviderDialogInitHelper {
  /// 初始化编辑模式的数据
  static void initForEdit({
    required AIProviderModel editProvider,
    required void Function(String) setName,
    required void Function(String) setApiKey,
    required void Function(String) setBaseUrl,
    required void Function(String) setDescription,
    required void Function(String) setSelectedProvider,
    required void Function(int) setPriority,
    required void Function(String?) setSelectedModelId,
    required void Function(double) setTemperature,
    required void Function(int) setMaxTokens,
    required void Function(double?) setTopP,
    required void Function(double?) setFrequencyPenalty,
    required void Function(double?) setPresencePenalty,
  }) {
    log('🎯 编辑模式：设置当前模型为 ${editProvider.supportedModels.first.modelId}');

    setName(editProvider.displayName);
    setApiKey(editProvider.apiKey);
    setBaseUrl(editProvider.baseUrl);
    setDescription(editProvider.description ?? '');

    // 确保 provider.name 在支持列表中
    final providerName = editProvider.name.toLowerCase();
    if (AppConstants.supportedAIProviders.containsKey(providerName)) {
      setSelectedProvider(providerName);
    } else {
      // 如果不在支持列表中，使用custom或第一个可用的
      setSelectedProvider(
          AppConstants.supportedAIProviders.containsKey('custom')
              ? 'custom'
              : AppConstants.supportedAIProviders.keys.first);
    }

    // 确保优先级值在有效范围内（1-10）
    setPriority(editProvider.priority.clamp(1, 10));

    // 关键修复：初始化当前配置的模型
    if (editProvider.supportedModels.isNotEmpty) {
      setSelectedModelId(editProvider.supportedModels.first.modelId);

      // 初始化模型参数
      final currentModel = editProvider.supportedModels.first;
      setTemperature(currentModel.temperature);
      setMaxTokens(currentModel.maxTokens);
      setTopP(currentModel.topP);
      setFrequencyPenalty(currentModel.frequencyPenalty);
      setPresencePenalty(currentModel.presencePenalty);
      log('🎯 编辑模式：加载模型参数 - temperature: ${currentModel.temperature}, maxTokens: ${currentModel.maxTokens}');
    }
  }
}
