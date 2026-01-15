// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../providers/ai_provider.dart';

/// Prompt编辑对话框组件
class PromptEditDialog extends StatefulWidget {
  final Map<String, dynamic>? prompt;
  final int? index;
  final Function(Map<String, dynamic>, int?) onSave;

  const PromptEditDialog({
    super.key,
    this.prompt,
    this.index,
    required this.onSave,
  });

  @override
  State<PromptEditDialog> createState() => _PromptEditDialogState();
}

class _PromptEditDialogState extends State<PromptEditDialog> {
  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  late TextEditingController _descriptionController;
  late TextEditingController _templateController;
  String? _selectedProviderId;
  String? _selectedModelId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.prompt?['name'] ?? '');
    _categoryController =
        TextEditingController(text: widget.prompt?['category'] ?? '');
    _descriptionController =
        TextEditingController(text: widget.prompt?['description'] ?? '');
    _templateController =
        TextEditingController(text: widget.prompt?['template'] ?? '');
    _selectedProviderId = widget.prompt?['aiProviderId'];
    _selectedModelId = widget.prompt?['modelId'];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _templateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aiProvider = Provider.of<AIProvider>(context, listen: false);
    final providers = aiProvider.providers;
    final isEdit = widget.prompt != null;

    return AlertDialog(
      title: Text(isEdit ? '编辑Prompt' : '添加Prompt'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '名称',
                  hintText: '请输入Prompt名称',
                ),
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: '分类',
                  hintText: '请输入Prompt分类',
                ),
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: '描述',
                  hintText: '请输入Prompt描述',
                ),
                maxLines: 2,
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: _templateController,
                decoration: const InputDecoration(
                  labelText: '模板内容',
                  hintText: '请输入Prompt模板，使用{content}、{values}等参数',
                ),
                maxLines: 5,
              ),
              SizedBox(height: 16.h),
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: _selectedProviderId,
                decoration: const InputDecoration(
                  labelText: 'AI服务商（可选）',
                  hintText: '选择AI服务商',
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('使用默认服务商'),
                  ),
                  ...providers.map((provider) {
                    return DropdownMenuItem(
                      value: provider.id,
                      child: Text(provider.displayName),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedProviderId = value;
                    _selectedModelId = null;
                  });
                },
              ),
              if (_selectedProviderId != null) ...[
                SizedBox(height: 16.h),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: _selectedModelId,
                  decoration: const InputDecoration(
                    labelText: 'AI模型（可选）',
                    hintText: '选择AI模型',
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('使用默认模型'),
                    ),
                    ...(providers
                                .where((p) => p.id == _selectedProviderId)
                                .firstOrNull
                                ?.supportedModels ??
                            [])
                        .map((model) {
                      return DropdownMenuItem(
                        value: model.modelId,
                        child: Text(model.displayName),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedModelId = value;
                    });
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () {
            final newPrompt = {
              'id': widget.prompt?['id'] ??
                  'prompt_${DateTime.now().millisecondsSinceEpoch}',
              'name': _nameController.text,
              'category': _categoryController.text,
              'description': _descriptionController.text,
              'template': _templateController.text,
              'enabled': widget.prompt?['enabled'] ?? true,
              'createdAt': widget.prompt?['createdAt'] ?? DateTime.now(),
              'aiProviderId': _selectedProviderId,
              'modelId': _selectedModelId,
            };

            widget.onSave(newPrompt, widget.index);
            Navigator.pop(context);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isEdit ? 'Prompt修改成功' : 'Prompt添加成功'),
                backgroundColor: Colors.green,
              ),
            );
          },
          child: Text(isEdit ? '保存' : '添加'),
        ),
      ],
    );
  }
}
