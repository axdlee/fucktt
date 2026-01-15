// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/ai_provider_model.dart';
import '../molecular/form_field_widget.dart';
import '../molecular/ai_model_selector_widget.dart';
import '../molecular/ai_provider_selector.dart';
import '../molecular/priority_slider.dart';
import '../molecular/ai_provider_api_key_field.dart';
import 'ai_model_advanced_params_section.dart';

/// AI Provider 表单字段组合
class AIProviderFormFields extends StatelessWidget {
  // 控制器
  final TextEditingController nameController;
  final TextEditingController apiKeyController;
  final TextEditingController baseUrlController;
  final TextEditingController descriptionController;

  // 服务商选择
  final String selectedProvider;
  final ValueChanged<String?> onProviderChanged;

  // API密钥和URL
  final bool isPasswordVisible;
  final VoidCallback onTogglePassword;
  final ValueChanged<String> onApiKeyChanged;
  final ValueChanged<String> onBaseUrlChanged;
  final VoidCallback onLoadModels;

  // 模型选择
  final bool showModelSelector;
  final List<ModelConfig> availableModels;
  final String? selectedModelId;
  final bool isLoadingModels;
  final bool isEditMode;
  final VoidCallback onRefreshModels;
  final ValueChanged<ModelConfig?> onModelSelected;

  // 高级参数
  final double temperature;
  final int maxTokens;
  final double? topP;
  final double? frequencyPenalty;
  final double? presencePenalty;
  final bool showAdvancedParams;
  final ValueChanged<double> onTemperatureChanged;
  final ValueChanged<int> onMaxTokensChanged;
  final ValueChanged<double?> onTopPChanged;
  final ValueChanged<double?> onFrequencyPenaltyChanged;
  final ValueChanged<double?> onPresencePenaltyChanged;
  final ValueChanged<bool> onAdvancedParamsExpansionChanged;
  final VoidCallback onResetAdvancedParams;

  // 优先级
  final int priority;
  final ValueChanged<int> onPriorityChanged;

  const AIProviderFormFields({
    super.key,
    required this.nameController,
    required this.apiKeyController,
    required this.baseUrlController,
    required this.descriptionController,
    required this.selectedProvider,
    required this.onProviderChanged,
    required this.isPasswordVisible,
    required this.onTogglePassword,
    required this.onApiKeyChanged,
    required this.onBaseUrlChanged,
    required this.onLoadModels,
    required this.showModelSelector,
    required this.availableModels,
    required this.selectedModelId,
    required this.isLoadingModels,
    required this.isEditMode,
    required this.onRefreshModels,
    required this.onModelSelected,
    required this.temperature,
    required this.maxTokens,
    this.topP,
    this.frequencyPenalty,
    this.presencePenalty,
    required this.showAdvancedParams,
    required this.onTemperatureChanged,
    required this.onMaxTokensChanged,
    required this.onTopPChanged,
    required this.onFrequencyPenaltyChanged,
    required this.onPresencePenaltyChanged,
    required this.onAdvancedParamsExpansionChanged,
    required this.onResetAdvancedParams,
    required this.priority,
    required this.onPriorityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 服务商选择
        AIProviderSelector(
          selectedProvider: selectedProvider,
          onProviderChanged: onProviderChanged,
        ),
        SizedBox(height: 16.h),

        // 显示名称
        FormFieldWidget(
          controller: nameController,
          label: '显示名称',
          hint: '例如：我的OpenAI服务',
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '请输入显示名称';
            }
            return null;
          },
        ),
        SizedBox(height: 16.h),

        // API密钥和基础URL
        AIProviderApiKeyField(
          controller: apiKeyController,
          isPasswordVisible: isPasswordVisible,
          onTogglePassword: onTogglePassword,
          onApiKeyChanged: onApiKeyChanged,
          baseUrlController: baseUrlController,
          onBaseUrlChanged: onBaseUrlChanged,
          onLoadModels: onLoadModels,
        ),
        SizedBox(height: 16.h),

        // 模型选择器
        if (showModelSelector) ...[
          AIModelSelectorWidget(
            availableModels: availableModels,
            selectedModelId: selectedModelId,
            isLoadingModels: isLoadingModels,
            isEditMode: isEditMode,
            onRefreshModels: onRefreshModels,
            onModelSelected: onModelSelected,
          ),
          SizedBox(height: 16.h),
        ],

        // 高级参数
        AIModelAdvancedParamsSection(
          temperature: temperature,
          maxTokens: maxTokens,
          topP: topP,
          frequencyPenalty: frequencyPenalty,
          presencePenalty: presencePenalty,
          initiallyExpanded: showAdvancedParams,
          onTemperatureChanged: onTemperatureChanged,
          onMaxTokensChanged: onMaxTokensChanged,
          onTopPChanged: onTopPChanged,
          onFrequencyPenaltyChanged: onFrequencyPenaltyChanged,
          onPresencePenaltyChanged: onPresencePenaltyChanged,
          onExpansionChanged: onAdvancedParamsExpansionChanged,
          onResetToDefaults: onResetAdvancedParams,
        ),
        SizedBox(height: 16.h),

        // 优先级
        PrioritySlider(
          priority: priority,
          onPriorityChanged: onPriorityChanged,
        ),
        SizedBox(height: 16.h),

        // 描述
        FormFieldWidget(
          controller: descriptionController,
          label: '描述（可选）',
          hint: '简要描述这个AI服务的用途',
          maxLines: 2,
        ),
      ],
    );
  }
}
