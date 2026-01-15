// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';
import '../../models/value_template_model.dart';
import '../organism/value_template_card.dart';

/// 过滤后的价值观列表组件
///
/// 用于显示过滤后的价值观模板列表，支持搜索和分类筛选
class FilteredValuesListWidget extends StatelessWidget {
  const FilteredValuesListWidget({
    super.key,
    required this.templates,
    required this.searchQuery,
    required this.selectedCategory,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onWeightChanged,
    required this.onAddNew,
  });

  /// 所有模板
  final List<ValueTemplateModel> templates;

  /// 搜索查询
  final String searchQuery;

  /// 选中的分类
  final String selectedCategory;

  /// 切换模板状态回调
  final Function(String) onToggle;

  /// 编辑模板回调
  final Function(ValueTemplateModel) onEdit;

  /// 删除模板回调
  final Function(String)? onDelete;

  /// 更新权重回调
  final Function(String, double) onWeightChanged;

  /// 添加新模板回调
  final VoidCallback onAddNew;

  // 常量样式
  static const double _kItemSpacing = 12.0;
  static const double _kItemExtent = 120.0; // ValueTemplateCard 的平均高度

  @override
  Widget build(BuildContext context) {
    var filteredTemplates = templates;

    // 应用搜索筛选
    if (searchQuery.isNotEmpty) {
      filteredTemplates = templates.where((template) {
        return template.name
                .toLowerCase()
                .contains(searchQuery.toLowerCase()) ||
            template.description
                .toLowerCase()
                .contains(searchQuery.toLowerCase());
      }).toList();
    }

    // 应用分类筛选
    if (selectedCategory != '全部') {
      filteredTemplates = filteredTemplates.where((template) {
        return template.category == selectedCategory;
      }).toList();
    }

    if (filteredTemplates.isEmpty) {
      return _EmptyStateWidget(onAddNew: onAddNew);
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: filteredTemplates.length,
      itemExtent: _kItemExtent,
      itemBuilder: (context, index) {
        final template = filteredTemplates[index];
        return Padding(
          padding: EdgeInsets.only(bottom: _kItemSpacing.h),
          child: ValueTemplateCard(
            template: template,
            onToggle: () => onToggle(template.id),
            onEdit: () => onEdit(template),
            onDelete:
                template.isCustom ? () => onDelete?.call(template.id) : null,
            onWeightChanged: (weight) => onWeightChanged(template.id, weight),
          ),
        );
      },
    );
  }
}

/// 空状态组件
///
/// 当没有找到匹配的价值观模板时显示
class _EmptyStateWidget extends StatelessWidget {
  const _EmptyStateWidget({
    required this.onAddNew,
  });

  /// 添加新模板回调
  final VoidCallback onAddNew;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64.sp,
            color: AppConstants.textTertiaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            '没有找到匹配的价值观模板',
            style: TextStyle(
              fontSize: 16.sp,
              color: AppConstants.textTertiaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          TextButton(
            onPressed: onAddNew,
            child: const Text('创建新的价值观'),
          ),
        ],
      ),
    );
  }
}
