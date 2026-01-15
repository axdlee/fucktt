// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/value_template_model.dart';
import '../../providers/values_provider.dart';
import '../../constants/app_constants.dart';
import '../../utils/validation_helper.dart';
import 'value_form_text_field.dart';
import 'value_category_selector.dart';
import 'value_weight_slider.dart';

/// 添加价值观对话框
class AddValueDialog extends StatefulWidget {
  final ValueTemplateModel? editTemplate; // 编辑模式下的模板

  const AddValueDialog({super.key, this.editTemplate});

  @override
  State<AddValueDialog> createState() => _AddValueDialogState();
}

class _AddValueDialogState extends State<AddValueDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _keywordsController = TextEditingController();
  final _negativeKeywordsController = TextEditingController();

  String _selectedCategory = AppConstants.valueCategories.first;
  double _weight = 0.5;
  bool get _isEditMode => widget.editTemplate != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      _initForEdit();
    }
  }

  void _initForEdit() {
    final template = widget.editTemplate!;
    _nameController.text = template.name;
    _descriptionController.text = template.description;
    _keywordsController.text = template.keywords.join(',');
    _negativeKeywordsController.text = template.negativeKeywords.join(',');
    _selectedCategory = template.category;
    _weight = template.weight;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _keywordsController.dispose();
    _negativeKeywordsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.all(16.w),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxHeight: 0.8.sh),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题栏
            _buildHeader(),
            // 表单内容
            Flexible(child: _buildFormContent()),
          ],
        ),
      ),
    );
  }

  /// 构建标题栏
  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12.r),
          topRight: Radius.circular(12.r),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.add_circle_outline,
            color: Colors.white,
            size: 24.sp,
          ),
          SizedBox(width: 8.w),
          Text(
            _isEditMode ? '编辑价值观' : '创建新的价值观',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  /// 构建表单内容
  Widget _buildFormContent() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 名称输入
            ValueFormTextField(
              controller: _nameController,
              label: '价值观名称',
              hint: '例如：正面价值观',
              validator: (value) {
                // 集成安全验证
                final validationError = ValidationHelper.validateText(
                  value,
                  fieldName: '价值观名称',
                  minLength: 2,
                  maxLength: 50,
                );
                return validationError;
              },
            ),
            SizedBox(height: 16.h),
            // 分类选择
            ValueCategorySelector(
              selectedCategory: _selectedCategory,
              onCategoryChanged: (category) {
                setState(() {
                  _selectedCategory = category;
                });
              },
            ),
            SizedBox(height: 16.h),
            // 描述输入
            ValueFormTextField(
              controller: _descriptionController,
              label: '价值观描述',
              hint: '简要描述这个价值观的含义和目的',
              maxLines: 3,
              validator: (value) {
                // 集成安全验证
                final validationError = ValidationHelper.validateText(
                  value,
                  fieldName: '价值观描述',
                  minLength: 10,
                  maxLength: 500,
                );
                return validationError;
              },
            ),
            SizedBox(height: 16.h),
            // 正面关键词
            ValueFormTextField(
              controller: _keywordsController,
              label: '正面关键词',
              hint: '用逗号分隔，例如：正能量,积极,向上',
              maxLines: 2,
            ),
            SizedBox(height: 16.h),
            // 负面关键词
            ValueFormTextField(
              controller: _negativeKeywordsController,
              label: '负面关键词',
              hint: '用逗号分隔，例如：负面,消极,抱怨',
              maxLines: 2,
            ),
            SizedBox(height: 16.h),
            // 权重调节
            ValueWeightSlider(
              weight: _weight,
              onWeightChanged: (value) {
                setState(() {
                  _weight = value;
                });
              },
            ),
            SizedBox(height: 24.h),
            // 按钮组
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  /// 构建操作按钮
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              side: BorderSide(color: AppConstants.dividerColor),
            ),
            child: Text(
              '取消',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: ElevatedButton(
            onPressed: _createValue,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 12.h),
              elevation: 0,
            ),
            child: Text(
              '创建',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 创建价值观
  void _createValue() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final valuesProvider = context.read<ValuesProvider>();

    // 解析关键词
    final keywords = _keywordsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final negativeKeywords = _negativeKeywordsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    // 创建价值观模板
    final template = valuesProvider.createCustomTemplate(
      name: _nameController.text.trim(),
      category: _selectedCategory,
      description: _descriptionController.text.trim(),
      keywords: keywords,
      negativeKeywords: negativeKeywords,
      weight: _weight,
    );

    // 添加到Provider
    valuesProvider.addTemplate(template);

    // 关闭对话框
    Navigator.of(context).pop();

    // 显示成功提示
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('价值观"${template.name}"创建成功'),
        backgroundColor: AppConstants.successColor,
      ),
    );
  }
}
