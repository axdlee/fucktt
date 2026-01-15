// ignore_for_file: avoid_print
import 'package:flutter/material.dart';

import '../../constants/app_constants.dart';
import '../../models/ai_provider_model.dart';
import '../../providers/ai_provider.dart';

/// AI服务测试连接助手
class AIProviderTestHelper {
  /// 测试连接
  static Future<void> testConnection({
    required BuildContext context,
    required AIProvider aiProvider,
    required String selectedProvider,
    required String apiKey,
    required String baseUrl,
    required String displayName,
    required String? description,
    required List<ModelConfig> effectiveModels,
  }) async {
    try {
      // 创建临时的AI服务提供商进行测试，使用智能模型选择
      AIProviderModel tempProvider;

      switch (selectedProvider) {
        case 'openai':
          tempProvider = aiProvider.createOpenAIProvider(
            apiKey: apiKey,
            baseUrl: baseUrl,
          );
          break;
        case 'deepseek':
          tempProvider = aiProvider.createDeepSeekProvider(
            apiKey: apiKey,
            baseUrl: baseUrl,
          );
          break;
        default:
          // 对于其他类型，使用通用创建方法
          tempProvider = aiProvider.createCustomProvider(
            name: selectedProvider,
            displayName: displayName,
            apiKey: apiKey,
            baseUrl: baseUrl,
            description: description,
          );
          break;
      }

      // 关键修复：为临时provider设置正确的模型配置
      tempProvider = tempProvider.copyWith(
        supportedModels: effectiveModels,
      );

      final result = await aiProvider.testProvider(tempProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result ? '连接测试成功！' : '连接测试失败，请检查配置信息。'),
            backgroundColor:
                result ? AppConstants.successColor : AppConstants.errorColor,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('测试失败：$e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }
}
