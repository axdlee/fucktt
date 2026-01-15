// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';

import '../../models/ai_provider_model.dart';
import '../molecular/ai_provider_defaults.dart';
import '../molecular/ai_provider_dialog_init_helper.dart';

/// AI提供商对话框初始化助手 - 简化版
class AIProviderDialogInitHelperV2 {
  /// 获取初始提供商
  static String getInitialProvider() {
    const providers = ['openai', 'anthropic', 'deepseek'];
    return providers.first;
  }

  /// 更新提供商默认值
  static void updateProviderDefaults({
    required String selectedProvider,
    required TextEditingController nameController,
    required TextEditingController baseUrlController,
    required TextEditingController descriptionController,
    required void Function(bool) setShowModelSelector,
  }) {
    final defaults = AIProviderDefaults.getProviderDefaults(selectedProvider);
    nameController.text = defaults['name'] ?? '';
    baseUrlController.text = defaults['baseUrl'] ?? '';
    descriptionController.text = defaults['description'] ?? '';
    if (baseUrlController.text.trim().isNotEmpty) {
      setShowModelSelector(true);
    }
  }

  /// 初始化编辑模式
  static void initForEditV2({
    required AIProviderModel editProvider,
    required TextEditingController nameController,
    required TextEditingController apiKeyController,
    required TextEditingController baseUrlController,
    required TextEditingController descriptionController,
    required void Function(String) setSelectedProvider,
    required void Function(int) setPriority,
    required void Function(String?) setSelectedModelId,
    required void Function(double) setTemperature,
    required void Function(int) setMaxTokens,
    required void Function(double?) setTopP,
    required void Function(double?) setFrequencyPenalty,
    required void Function(double?) setPresencePenalty,
    required void Function(bool) setShowModelSelector,
    required void Function() loadAvailableModels,
  }) {
    AIProviderDialogInitHelper.initForEdit(
      editProvider: editProvider,
      setName: (v) => nameController.text = v,
      setApiKey: (v) => apiKeyController.text = v,
      setBaseUrl: (v) => baseUrlController.text = v,
      setDescription: (v) => descriptionController.text = v,
      setSelectedProvider: setSelectedProvider,
      setPriority: setPriority,
      setSelectedModelId: setSelectedModelId,
      setTemperature: setTemperature,
      setMaxTokens: setMaxTokens,
      setTopP: setTopP,
      setFrequencyPenalty: setFrequencyPenalty,
      setPresencePenalty: setPresencePenalty,
    );

    if (apiKeyController.text.trim().isNotEmpty &&
        baseUrlController.text.trim().isNotEmpty) {
      setShowModelSelector(true);
      WidgetsBinding.instance
          .addPostFrameCallback((_) => loadAvailableModels());
    }
  }
}
