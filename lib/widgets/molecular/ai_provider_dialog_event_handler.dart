// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../../models/ai_provider_model.dart';
import '../molecular/ai_model_config_helper.dart';

/// AI提供商对话框事件处理器
class AIProviderDialogEventHandler {
  /// 处理提供商变更
  static void handleProviderChanged({
    required String? value,
    required void Function(void Function()) setState,
    required String selectedProvider,
    required void Function(String) setSelectedProvider,
    required void Function(String?) setSelectedModelId,
    required List<ModelConfig> availableModels,
    required void Function(bool) setShowModelSelector,
    required void Function() updateProviderDefaults,
  }) {
    if (value != null) {
      setState(() {
        setSelectedProvider(value);
        setSelectedModelId(null);
        availableModels.clear();
        setShowModelSelector(false);
      });
      updateProviderDefaults();
    }
  }

  /// 处理凭证变更
  static void handleCredentialsChanged({
    required String value,
    required void Function(void Function()) setState,
    required String apiKeyText,
    required String baseUrlText,
    required void Function(bool) setShowModelSelector,
  }) {
    setState(() {
      setShowModelSelector(
        apiKeyText.trim().isNotEmpty && baseUrlText.trim().isNotEmpty,
      );
    });
  }

  /// 重置高级参数
  static void resetAdvancedParams({
    required void Function(void Function()) setState,
    required void Function(double) setTemperature,
    required void Function(int) setMaxTokens,
    required void Function(double?) setTopP,
    required void Function(double?) setFrequencyPenalty,
    required void Function(double?) setPresencePenalty,
  }) {
    setState(() {
      setTemperature(0.7);
      setMaxTokens(4096);
      setTopP(1.0);
      setFrequencyPenalty(0.0);
      setPresencePenalty(0.0);
    });
  }

  /// 获取有效支持的模型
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
    return AIModelConfigHelper.getEffectiveSupportedModels(
      selectedModelId: selectedModelId,
      availableModels: availableModels,
      selectedProvider: selectedProvider,
      baseUrl: baseUrl,
      temperature: temperature,
      maxTokens: maxTokens,
      topP: topP,
      frequencyPenalty: frequencyPenalty,
      presencePenalty: presencePenalty,
      getDefaultModels: getDefaultModels,
    );
  }
}
