// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/ai_provider.dart';
import '../../models/ai_provider_model.dart';
import '../molecular/ai_provider_test_helper.dart';
import '../molecular/ai_provider_save_helper.dart';

/// AI提供商对话框核心逻辑处理器
class AIProviderDialogCoreHandler {
  /// 测试连接
  static Future<void> testConnection({
    required BuildContext context,
    required GlobalKey<FormState> formKey,
    required void Function(bool) setTesting,
    required String selectedProvider,
    required String apiKey,
    required String baseUrl,
    required String displayName,
    required String description,
    required List<ModelConfig> effectiveModels,
  }) async {
    if (!formKey.currentState!.validate()) return;
    setTesting(true);
    await AIProviderTestHelper.testConnection(
      context: context,
      aiProvider: context.read<AIProvider>(),
      selectedProvider: selectedProvider,
      apiKey: apiKey,
      baseUrl: baseUrl,
      displayName: displayName,
      description: description,
      effectiveModels: effectiveModels,
    );
    setTesting(false);
  }

  /// 添加/更新提供商
  static Future<void> saveProvider({
    required BuildContext context,
    required GlobalKey<FormState> formKey,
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
    if (!formKey.currentState!.validate()) return;
    await AIProviderSaveHelper.saveProvider(
      context: context,
      aiProvider: context.read<AIProvider>(),
      isEditMode: isEditMode,
      editProvider: editProvider,
      selectedProvider: selectedProvider,
      displayName: displayName,
      apiKey: apiKey,
      baseUrl: baseUrl,
      description: description?.isEmpty ?? true ? null : description,
      priority: priority,
      effectiveModels: effectiveModels,
    );
  }
}
