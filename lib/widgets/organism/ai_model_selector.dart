// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'dart:developer';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/ai_provider_model.dart';
import '../../providers/ai_provider.dart';
import '../molecular/model_selector_empty_state.dart';
import '../molecular/provider_dropdown_selector.dart';
import '../molecular/model_dropdown_selector.dart';
import '../molecular/model_custom_input.dart';
import '../molecular/model_info_display.dart';

/// 增强的AI模型选择器组件 - 支持动态获取模型列表和自定义配置
class AIModelSelector extends StatefulWidget {
  final String? selectedProviderId;
  final String? selectedModelId;
  final Function(String? providerId, String? modelId)? onModelChanged;
  final bool enabled;
  final bool allowCustomModel;
  final bool showModelRefresh;

  const AIModelSelector({
    super.key,
    this.selectedProviderId,
    this.selectedModelId,
    this.onModelChanged,
    this.enabled = true,
    this.allowCustomModel = true,
    this.showModelRefresh = true,
  });

  @override
  State<AIModelSelector> createState() => _AIModelSelectorState();
}

class _AIModelSelectorState extends State<AIModelSelector> {
  String? _selectedProviderId;
  String? _selectedModelId;
  List<ModelConfig> _availableModels = [];
  bool _isLoadingModels = false;
  bool _isCustomModel = false;
  final TextEditingController _customModelController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedProviderId = widget.selectedProviderId;
    _selectedModelId = widget.selectedModelId;
    if (_selectedModelId != null) {
      _customModelController.text = _selectedModelId!;
    }
    if (_selectedProviderId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadModelsForProvider(_selectedProviderId!);
      });
    }
  }

  @override
  void didUpdateWidget(AIModelSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedProviderId != oldWidget.selectedProviderId) {
      _selectedProviderId = widget.selectedProviderId;
      if (_selectedProviderId != null) {
        _loadModelsForProvider(_selectedProviderId!);
      }
    }
    if (widget.selectedModelId != oldWidget.selectedModelId) {
      _selectedModelId = widget.selectedModelId;
      if (_selectedModelId != null) {
        _customModelController.text = _selectedModelId!;
      }
    }
  }

  @override
  void dispose() {
    _customModelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AIProvider>(
      builder: (context, aiProvider, child) {
        final healthyProviders = aiProvider.healthyProviders;

        if (healthyProviders.isEmpty) {
          return const ModelSelectorEmptyState();
        }

        // 自动选择第一个provider
        if (_selectedProviderId == null ||
            !healthyProviders.any((p) => p.id == _selectedProviderId)) {
          _selectedProviderId = healthyProviders.first.id;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _loadModelsForProvider(_selectedProviderId!);
          });
        }

        final selectedProvider = healthyProviders
            .where((p) => p.id == _selectedProviderId)
            .firstOrNull;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProviderDropdownSelector(
              providers: healthyProviders,
              selectedProviderId: _selectedProviderId,
              enabled: widget.enabled,
              onChanged: _handleProviderChanged,
            ),
            SizedBox(height: 12.h),
            if (selectedProvider != null) ...[
              _isCustomModel
                  ? ModelCustomInput(
                      controller: _customModelController,
                      onChanged: _handleCustomModelChanged,
                      onSwitchToDropdown: widget.allowCustomModel
                          ? () => setState(() => _isCustomModel = false)
                          : null,
                    )
                  : ModelDropdownSelector(
                      models: _availableModels,
                      selectedModelId: _selectedModelId,
                      isLoading: _isLoadingModels,
                      enabled: widget.enabled,
                      showRefreshButton: widget.showModelRefresh,
                      showCustomButton: widget.allowCustomModel,
                      onChanged: _handleModelChanged,
                      onRefresh: () => _refreshModels(selectedProvider),
                      onSwitchToCustom: widget.allowCustomModel
                          ? () => setState(() => _isCustomModel = true)
                          : null,
                    ),
              if (_selectedModelId != null || _isCustomModel)
                ModelInfoDisplay(
                  modelConfig: _getSelectedModelConfig(),
                ),
            ],
          ],
        );
      },
    );
  }

  void _handleProviderChanged(String? value) {
    setState(() {
      _selectedProviderId = value;
      _selectedModelId = null;
      _isCustomModel = false;
      _availableModels.clear();
    });
    if (value != null) _loadModelsForProvider(value);
    _notifyChange();
  }

  void _handleModelChanged(String? value) {
    setState(() => _selectedModelId = value);
    _notifyChange();
  }

  void _handleCustomModelChanged(String value) {
    setState(
        () => _selectedModelId = value.trim().isEmpty ? null : value.trim());
    _notifyChange();
  }

  Future<void> _loadModelsForProvider(String providerId) async {
    final aiProvider = context.read<AIProvider>();
    final provider =
        aiProvider.providers.where((p) => p.id == providerId).firstOrNull;
    if (provider == null) return;

    setState(() => _isLoadingModels = true);

    try {
      final models = provider.supportedModels;
      if (mounted) {
        setState(() {
          _availableModels = models;
          _isLoadingModels = false;
          // 自动选择第一个模型
          if (_selectedModelId == null && models.isNotEmpty) {
            _selectedModelId = models.first.modelId;
            _notifyChange();
          }
        });
      }
    } catch (e) {
      log('加载模型失败: $e');
      if (mounted) {
        setState(() {
          _availableModels = [];
          _isLoadingModels = false;
        });
      }
    }
  }

  Future<void> _refreshModels(AIProviderModel provider) async {
    await _loadModelsForProvider(provider.id);
  }

  void _notifyChange() {
    widget.onModelChanged?.call(_selectedProviderId, _selectedModelId);
  }

  ModelConfig? _getSelectedModelConfig() {
    if (_selectedModelId == null) return null;
    if (_isCustomModel) {
      return ModelConfig(
        modelId: _selectedModelId!,
        displayName: _selectedModelId!,
        temperature: 0.7,
        maxTokens: 4096,
      );
    }
    return _availableModels
        .where((m) => m.modelId == _selectedModelId)
        .firstOrNull;
  }
}
