// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../utils/validation_helper.dart';
import 'form_field_widget.dart';

/// AI服务密钥字段组件（带自动模型加载和安全验证）
class AIProviderApiKeyField extends StatefulWidget {
  final TextEditingController controller;
  final bool isPasswordVisible;
  final VoidCallback onTogglePassword;
  final ValueChanged<String>? onApiKeyChanged;
  final TextEditingController baseUrlController;
  final ValueChanged<String>? onBaseUrlChanged;
  final VoidCallback onLoadModels;

  const AIProviderApiKeyField({
    super.key,
    required this.controller,
    required this.isPasswordVisible,
    required this.onTogglePassword,
    required this.onApiKeyChanged,
    required this.baseUrlController,
    required this.onBaseUrlChanged,
    required this.onLoadModels,
  });

  @override
  State<AIProviderApiKeyField> createState() => _AIProviderApiKeyFieldState();
}

class _AIProviderApiKeyFieldState extends State<AIProviderApiKeyField> {
  Timer? _loadModelsTimer;

  @override
  void dispose() {
    _loadModelsTimer?.cancel();
    super.dispose();
  }

  /// 延迟加载模型
  void _loadModelsAfterDelay() {
    _loadModelsTimer?.cancel();
    _loadModelsTimer = Timer(const Duration(milliseconds: 1000), () {
      widget.onLoadModels();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // API密钥
        FormFieldWidget(
          controller: widget.controller,
          label: 'API密钥',
          hint: '请输入您的API密钥',
          obscureText: !widget.isPasswordVisible,
          isPasswordVisible: widget.isPasswordVisible,
          onTogglePassword: widget.onTogglePassword,
          validator: (value) {
            // 集成安全验证
            final validationError = ValidationHelper.validateApiKey(value);
            if (validationError != null) {
              return validationError;
            }
            return null;
          },
          onChanged: (value) {
            widget.onApiKeyChanged?.call(value);
            _loadModelsAfterDelay();
          },
        ),

        SizedBox(height: 16.h),

        // 基础URL
        FormFieldWidget(
          controller: widget.baseUrlController,
          label: '基础URL',
          hint: 'API服务的基础URL地址',
          validator: (value) {
            // 集成安全验证
            final validationError = ValidationHelper.validateUrl(value);
            if (validationError != null) {
              return validationError;
            }
            return null;
          },
          onChanged: (value) {
            widget.onBaseUrlChanged?.call(value);
            _loadModelsAfterDelay();
          },
        ),
      ],
    );
  }
}
