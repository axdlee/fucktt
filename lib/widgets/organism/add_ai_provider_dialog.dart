import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';
import '../../providers/ai_provider.dart';
import '../molecular/ai_provider_defaults.dart';
import '../molecular/dialog_title_bar.dart';
import '../molecular/ai_provider_service_helper.dart';
import '../molecular/ai_provider_test_helper.dart';
import '../molecular/ai_provider_save_helper.dart';
import '../molecular/ai_model_loader_helper.dart';
import '../molecular/dialog_action_buttons.dart';
import '../molecular/ai_provider_dialog_event_handler.dart';
import '../molecular/ai_provider_dialog_init_helper_v2.dart';
import '../molecular/ai_provider_dialog_core_handler.dart';
import '../molecular/ai_provider_dialog_model_loader.dart';
import 'ai_provider_form_fields.dart';

/// 添加AI服务提供商对话框
class AddAIProviderDialog extends StatefulWidget {
  final AIProviderModel? editProvider;
  const AddAIProviderDialog({super.key, this.editProvider});
  @override
  State<AddAIProviderDialog> createState() => _AddAIProviderDialogState();
}

class _AddAIProviderDialogState extends State<AddAIProviderDialog> {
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
  bool get _isEditMode => widget.editProvider != null;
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
  @override
  void initState() {
    super.initState();
    _isTestingNotifier = ValueNotifier<bool>(false);
    _isPasswordVisibleNotifier = ValueNotifier<bool>(false);
    _isLoadingModelsNotifier = ValueNotifier<bool>(false);
    _temperatureNotifier = ValueNotifier<double>(0.7);
    _selectedProvider = AIProviderDialogInitHelperV2.getInitialProvider();
    if (_isEditMode) {
      _initForEdit();
    } else {
      _updateProviderDefaults();
    }
  }

  @override
  void dispose() {
    _isTestingNotifier.dispose();
    _isPasswordVisibleNotifier.dispose();
    _isLoadingModelsNotifier.dispose();
    _temperatureNotifier.dispose();
    _nameController.dispose();
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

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
  void _initForEdit() {
    AIProviderDialogInitHelperV2.initForEditV2(
      editProvider: widget.editProvider!,
      nameController: _nameController,
      apiKeyController: _apiKeyController,
      baseUrlController: _baseUrlController,
      descriptionController: _descriptionController,
      setSelectedProvider: (v) => _selectedProvider = v,
      setPriority: (v) => _priority = v,
      setSelectedModelId: (v) => _selectedModelId = v,
      setTemperature: (v) => _temperatureNotifier.value = v,
      setMaxTokens: (v) => _maxTokens = v,
      setTopP: (v) => _topP = v,
      setFrequencyPenalty: (v) => _frequencyPenalty = v,
      setPresencePenalty: (v) => _presencePenalty = v,
      setShowModelSelector: (v) => _showModelSelector = v,
      loadAvailableModels: _loadAvailableModels,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.all(16.w),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxHeight: 0.9.sh),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DialogTitleBar(
                title: _isEditMode ? '编辑AI服务' : '添加AI服务',
                icon: 'smart_toy',
                onClose: () => Navigator.of(context).pop()),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      AIProviderFormFields(
                          nameController: _nameController,
                          apiKeyController: _apiKeyController,
                          baseUrlController: _baseUrlController,
                          descriptionController: _descriptionController,
                          selectedProvider: _selectedProvider,
                          onProviderChanged: _handleProviderChanged,
                          isPasswordVisible: _isPasswordVisible,
                          onTogglePassword: () => setState(
                              () => _isPasswordVisible = !_isPasswordVisible),
                          onApiKeyChanged: _onCredentialsChanged,
                          onBaseUrlChanged: _onCredentialsChanged,
                          onLoadModels: _loadAvailableModels,
                          showModelSelector: _showModelSelector,
                          availableModels: _availableModels,
                          selectedModelId: _selectedModelId,
                          isLoadingModels: _isLoadingModels,
                          isEditMode: _isEditMode,
                          onRefreshModels: _loadAvailableModels,
                          onModelSelected: (model) => model != null
                              ? setState(() => _selectedModelId = model.modelId)
                              : null,
                          temperature: _temperature,
                          maxTokens: _maxTokens,
                          topP: _topP,
                          frequencyPenalty: _frequencyPenalty,
                          presencePenalty: _presencePenalty,
                          showAdvancedParams: _showAdvancedParams,
                          onTemperatureChanged: (v) =>
                              setState(() => _temperature = v),
                          onMaxTokensChanged: (v) =>
                              setState(() => _maxTokens = v),
                          onTopPChanged: (v) => setState(() => _topP = v),
                          onFrequencyPenaltyChanged: (v) =>
                              setState(() => _frequencyPenalty = v),
                          onPresencePenaltyChanged: (v) =>
                              setState(() => _presencePenalty = v),
                          onAdvancedParamsExpansionChanged: (expanded) =>
                              setState(() => _showAdvancedParams = expanded),
                          onResetAdvancedParams: () =>
                              AIProviderDialogEventHandler.resetAdvancedParams(
                                  setState: setState,
                                  setTemperature: (v) => _temperature = v,
                                  setMaxTokens: (v) => _maxTokens = v,
                                  setTopP: (v) => _topP = v,
                                  setFrequencyPenalty: (v) =>
                                      _frequencyPenalty = v,
                                  setPresencePenalty: (v) =>
                                      _presencePenalty = v),
                          priority: _priority,
                          onPriorityChanged: (v) =>
                              setState(() => _priority = v)),
                      SizedBox(height: 24.h),
                      DialogActionButtons(
                          isTesting: _isTesting,
                          onTest: _testConnection,
                          onCancel: () => Navigator.of(context).pop(),
                          onConfirm: _addProvider),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleProviderChanged(String? value) {
    AIProviderDialogEventHandler.handleProviderChanged(
        value: value,
        setState: setState,
        selectedProvider: _selectedProvider,
        setSelectedProvider: (v) => _selectedProvider = v,
        setSelectedModelId: (v) => _selectedModelId = v,
        availableModels: _availableModels,
        setShowModelSelector: (v) => _showModelSelector = v,
        updateProviderDefaults: _updateProviderDefaults);
  }

  void _updateProviderDefaults() {
    setState(() {
      final provider = _selectedProvider.toLowerCase();
      if (provider == 'openai' || _baseUrlController.text.contains('openai')) {
        _temperature = 0.7;
        _maxTokens = 4096;
        _topP = 1.0;
        _frequencyPenalty = 0.0;
        _presencePenalty = 0.0;
      } else if (provider == 'deepseek' ||
          _baseUrlController.text.contains('deepseek')) {
        _temperature = 0.7;
        _maxTokens = 8192;
        _topP = 1.0;
        _frequencyPenalty = 0.0;
        _presencePenalty = 0.0;
      } else {
        _temperature = 0.7;
        _maxTokens = 4096;
        _topP = 1.0;
        _frequencyPenalty = 0.0;
        _presencePenalty = 0.0;
      }
    });
  }

  void _onCredentialsChanged(String value) {
    AIProviderDialogEventHandler.handleCredentialsChanged(
        value: value,
        setState: setState,
        apiKeyText: _apiKeyController.text,
        baseUrlText: _baseUrlController.text,
        setShowModelSelector: (v) => _showModelSelector = v);
  }

  Future<void> _loadAvailableModels() async {
    await AIProviderDialogModelLoader.loadAvailableModels(
        apiKey: _apiKeyController.text.trim(),
        baseUrl: _baseUrlController.text.trim(),
        selectedProvider: _selectedProvider,
        currentSelectedModelId: _selectedModelId,
        isEditMode: _isEditMode,
        setState: setState,
        mounted: mounted,
        context: context,
        setAvailableModels: (models) => _availableModels = models,
        setSelectedModelId: (id) => _selectedModelId = id,
        setShowModelSelector: (show) => _showModelSelector = show,
        setIsLoadingModels: (loading) => _isLoadingModels = loading);
  }

  Future<void> _testConnection() async {
    await AIProviderDialogCoreHandler.testConnection(
        context: context,
        formKey: _formKey,
        setTesting: (v) => setState(() => _isTesting = v),
        selectedProvider: _selectedProvider,
        apiKey: _apiKeyController.text.trim(),
        baseUrl: _baseUrlController.text.trim(),
        displayName: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        effectiveModels: _getEffectiveSupportedModels());
  }

  Future<void> _addProvider() async {
    await AIProviderDialogCoreHandler.saveProvider(
        context: context,
        formKey: _formKey,
        isEditMode: _isEditMode,
        editProvider: widget.editProvider,
        selectedProvider: _selectedProvider,
        displayName: _nameController.text.trim(),
        apiKey: _apiKeyController.text.trim(),
        baseUrl: _baseUrlController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        priority: _priority,
        effectiveModels: _getEffectiveSupportedModels());
  }

  List<ModelConfig> _getEffectiveSupportedModels() {
    return AIProviderDialogEventHandler.getEffectiveSupportedModels(
        selectedModelId: _selectedModelId,
        availableModels: _availableModels,
        selectedProvider: _selectedProvider,
        baseUrl: _baseUrlController.text,
        temperature: _temperature,
        maxTokens: _maxTokens,
        topP: _topP,
        frequencyPenalty: _frequencyPenalty,
        presencePenalty: _presencePenalty,
        getDefaultModels: () =>
            AIProviderServiceHelper.getDefaultModelsForProvider(
                selectedProvider: _selectedProvider,
                baseUrl: _baseUrlController.text));
  }
}
