// ignore_for_file: prefer_const_literals_to_create_immutables, use_build_context_synchronously, prefer_final_locals, prefer_const_constructors, unawaited_futures, unnecessary_to_list_in_spreads, unused_element
import 'package:flutter/material.dart';

import '../../models/ai_provider_model.dart';

/// 添加AI服务对话框状态管理mixin
mixin AddAIProviderDialogStateMixin<T extends StatefulWidget> on State<T> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _apiKeyController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedProvider = 'openai';
  int _priority = 1;

  /// T079: 使用 ValueNotifier 优化高频状态变更
  late final ValueNotifier<bool> _isTestingNotifier;
  late final ValueNotifier<bool> _isPasswordVisibleNotifier;
  late final ValueNotifier<bool> _isLoadingModelsNotifier;
  late final ValueNotifier<double> _temperatureNotifier;

  bool get _isEditMode => false; // 由子类覆盖

  // 模型选择相关
  String? _selectedModelId;
  List<ModelConfig> _availableModels = [];
  bool _showModelSelector = false;

  // 模型参数配置
  int _maxTokens = 4096;
  double? _topP;
  double? _frequencyPenalty;
  double? _presencePenalty;
  bool _showAdvancedParams = false;

  GlobalKey<FormState> get formKey => _formKey;
  TextEditingController get nameController => _nameController;
  TextEditingController get apiKeyController => _apiKeyController;
  TextEditingController get baseUrlController => _baseUrlController;
  TextEditingController get descriptionController => _descriptionController;
  String get selectedProvider => _selectedProvider;
  int get priority => _priority;
  String? get selectedModelId => _selectedModelId;
  List<ModelConfig> get availableModels => _availableModels;
  bool get showModelSelector => _showModelSelector;
  int get maxTokens => _maxTokens;
  double? get topP => _topP;
  double? get frequencyPenalty => _frequencyPenalty;
  double? get presencePenalty => _presencePenalty;
  bool get showAdvancedParams => _showAdvancedParams;

  // ValueNotifier getter/setter
  bool get _isTesting => _isTestingNotifier.value;
  set _isTesting(bool value) => _isTestingNotifier.value = value;

  bool get _isPasswordVisible => _isPasswordVisibleNotifier.value;
  set _isPasswordVisible(bool value) =>
      _isPasswordVisibleNotifier.value = value;

  bool get _isLoadingModels => _isLoadingModelsNotifier.value;
  set _isLoadingModels(bool value) => _isLoadingModelsNotifier.value = value;

  double get _temperature => _temperatureNotifier.value;
  set _temperature(double value) => _temperatureNotifier.value = value;

  void initStateMixin() {
    /// T079: 初始化 ValueNotifier
    _isTestingNotifier = ValueNotifier<bool>(false);
    _isPasswordVisibleNotifier = ValueNotifier<bool>(false);
    _isLoadingModelsNotifier = ValueNotifier<bool>(false);
    _temperatureNotifier = ValueNotifier<double>(0.7);
  }

  void disposeMixin() {
    // 清理 ValueNotifier
    _isTestingNotifier.dispose();
    _isPasswordVisibleNotifier.dispose();
    _isLoadingModelsNotifier.dispose();
    _temperatureNotifier.dispose();
    // 清理 TextEditingController
    _nameController.dispose();
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _descriptionController.dispose();
  }

  void updateState(VoidCallback fn) {
    setState(fn);
  }

  void setSelectedProvider(String value) {
    _selectedProvider = value;
  }

  void setSelectedModelId(String? value) {
    _selectedModelId = value;
  }

  void setPriority(int value) {
    _priority = value;
  }

  void setAvailableModels(List<ModelConfig> value) {
    _availableModels = value;
  }

  void setShowModelSelector(bool value) {
    _showModelSelector = value;
  }

  void setMaxTokens(int value) {
    _maxTokens = value;
  }

  void setTopP(double? value) {
    _topP = value;
  }

  void setFrequencyPenalty(double? value) {
    _frequencyPenalty = value;
  }

  void setPresencePenalty(double? value) {
    _presencePenalty = value;
  }

  void setShowAdvancedParams(bool value) {
    _showAdvancedParams = value;
  }

  void resetAdvancedParams() {
    _temperature = 0.7;
    _maxTokens = 4096;
    _topP = 1.0;
    _frequencyPenalty = 0.0;
    _presencePenalty = 0.0;
  }
}
