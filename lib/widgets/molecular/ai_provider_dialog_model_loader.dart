// ignore_for_file: prefer_final_locals, use_build_context_synchronously
import 'package:flutter/material.dart';

import '../../models/ai_provider_model.dart';
import '../molecular/ai_model_loader_helper.dart';

/// AI提供商对话框模型加载助手
class AIProviderDialogModelLoader {
  /// 加载可用模型
  static Future<void> loadAvailableModels({
    required String apiKey,
    required String baseUrl,
    required String selectedProvider,
    required String? currentSelectedModelId,
    required bool isEditMode,
    required void Function(void Function()) setState,
    required bool mounted,
    required BuildContext context,
    required void Function(List<ModelConfig>) setAvailableModels,
    required void Function(String?) setSelectedModelId,
    required void Function(bool) setShowModelSelector,
    required void Function(bool) setIsLoadingModels,
  }) async {
    setIsLoadingModels(true);
    final result = await AIModelLoaderHelper.loadAvailableModels(
      apiKey: apiKey,
      baseUrl: baseUrl,
      selectedProvider: selectedProvider,
      currentSelectedModelId: currentSelectedModelId,
      isEditMode: isEditMode,
    );
    if (mounted) {
      setState(() {
        setAvailableModels(result.models);
        setSelectedModelId(result.selectedModelId);
        setShowModelSelector(result.shouldShowSelector);
        setIsLoadingModels(false);
      });
      AIModelLoaderHelper.showLoadResultMessage(context, result);
    }
  }
}
