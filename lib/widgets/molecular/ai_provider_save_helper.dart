// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';

import '../../constants/app_constants.dart';
import '../../models/ai_provider_model.dart';
import '../../providers/ai_provider.dart';

/// AI服务添加/更新助手
class AIProviderSaveHelper {
  /// 保存AI服务提供商（添加或更新）
  static Future<void> saveProvider({
    required BuildContext context,
    required AIProvider aiProvider,
    required bool isEditMode,
    required AIProviderModel? editProvider,
    required String selectedProvider,
    required String displayName,
    required String apiKey,
    required String baseUrl,
    required String? description,
    required int priority,
    required List<ModelConfig> effectiveModels,
  }) async {
    try {
      AIProviderModel provider;

      if (isEditMode) {
        // 编辑模式：更新现有提供商
        provider = editProvider!.copyWith(
          displayName: displayName,
          apiKey: apiKey,
          baseUrl: baseUrl,
          description: (description != null || description!.isEmpty)
              ? null
              : description,
          priority: priority,
          // 确保有正确的模型配置
          supportedModels: effectiveModels,
        );

        await aiProvider.updateProvider(provider);
      } else {
        // 新增模式：创建新的提供商
        switch (selectedProvider) {
          case 'openai':
            provider = aiProvider.createOpenAIProvider(
              apiKey: apiKey,
              baseUrl: baseUrl,
            );
            break;
          case 'deepseek':
            provider = aiProvider.createDeepSeekProvider(
              apiKey: apiKey,
              baseUrl: baseUrl,
            );
            break;
          default:
            // 对于其他类型，使用通用创建方法
            provider = aiProvider.createCustomProvider(
              name: selectedProvider,
              displayName: displayName,
              apiKey: apiKey,
              baseUrl: baseUrl,
              description: description,
            );
            break;
        }

        // 设置自定义配置
        final updatedProvider = provider.copyWith(
          displayName: displayName,
          description: (description != null || description!.isEmpty)
              ? null
              : description,
          priority: priority,
          // 确保有正确的模型配置
          supportedModels: effectiveModels,
        );

        // 添加到Provider
        await aiProvider.addProvider(updatedProvider);
        provider = updatedProvider;
      }

      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('AI服务"$displayName"${isEditMode ? "更新" : "添加"}成功'),
            backgroundColor: AppConstants.successColor,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${isEditMode ? "更新" : "添加"}失败：$e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }
}
