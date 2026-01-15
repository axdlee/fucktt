// ignore_for_file: prefer_const_constructors
import 'dart:developer';
import 'package:flutter/material.dart';
import '../../models/ai_provider_model.dart';
import '../../constants/app_constants.dart';
import 'ai_provider_service_helper.dart';

/// AI模型加载辅助类
class AIModelLoaderHelper {
  /// 加载可用模型列表
  static Future<ModelLoadResult> loadAvailableModels({
    required String apiKey,
    required String baseUrl,
    required String selectedProvider,
    String? currentSelectedModelId,
    bool isEditMode = false,
  }) async {
    if (apiKey.isEmpty || baseUrl.isEmpty) {
      return ModelLoadResult(
        models: [],
        selectedModelId: null,
        shouldShowSelector: false,
      );
    }

    try {
      final models = await AIProviderServiceHelper.loadAvailableModels(
        apiKey: apiKey,
        baseUrl: baseUrl,
        selectedProvider: selectedProvider,
      );

      String? finalSelectedModelId = currentSelectedModelId;

      // 在编辑模式下，保持当前模型选择（如果存在于新列表中）
      if (isEditMode && currentSelectedModelId != null) {
        final modelExists =
            models.any((m) => m.modelId == currentSelectedModelId);
        if (!modelExists) {
          log('⚠️ 当前模型 $currentSelectedModelId 不在API返回的列表中，保持原选择');
          // 在编辑模式下，即使模型不在新列表中，也保持当前选择
        } else {
          log('✅ 当前模型 $currentSelectedModelId 在API列表中，保持选中');
        }
      } else if (!isEditMode &&
          currentSelectedModelId != null &&
          !models.any((m) => m.modelId == currentSelectedModelId)) {
        // 非编辑模式下，如果当前选中的模型不在列表中，清空选择
        finalSelectedModelId = null;
      }

      return ModelLoadResult(
        models: models,
        selectedModelId: finalSelectedModelId,
        shouldShowSelector: true,
        successMessage: models.isNotEmpty ? '成功获取${models.length}个可用模型' : null,
      );
    } catch (e) {
      return ModelLoadResult(
        models: [],
        selectedModelId: null,
        shouldShowSelector: true,
        errorMessage: '获取模型列表失败: $e',
      );
    }
  }

  /// 显示加载结果的消息
  static void showLoadResultMessage(
    BuildContext context,
    ModelLoadResult result,
  ) {
    if (result.successMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.successMessage!),
          backgroundColor: AppConstants.successColor,
          duration: Duration(seconds: 2),
        ),
      );
    } else if (result.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage!),
          backgroundColor: AppConstants.errorColor,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }
}

/// 模型加载结果
class ModelLoadResult {
  final List<ModelConfig> models;
  final String? selectedModelId;
  final bool shouldShowSelector;
  final String? successMessage;
  final String? errorMessage;

  ModelLoadResult({
    required this.models,
    required this.selectedModelId,
    required this.shouldShowSelector,
    this.successMessage,
    this.errorMessage,
  });
}
