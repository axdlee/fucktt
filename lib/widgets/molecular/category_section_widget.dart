// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/value_template_model.dart';
import '../atomic/app_card.dart';
import '../organism/value_template_card.dart';
import '../../constants/app_constants.dart';

/// 分类区域展示组件
///
/// 用于显示某个分类下的所有价值观模板
class CategorySectionWidget extends StatelessWidget {
  const CategorySectionWidget({
    super.key,
    required this.category,
    required this.templates,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  /// 分类名称
  final String category;

  /// 该分类下的模板列表
  final List<ValueTemplateModel> templates;

  /// 切换模板状态回调
  final Function(String) onToggle;

  /// 编辑模板回调
  final Function(ValueTemplateModel) onEdit;

  /// 删除模板回调（可选，只有自定义模板才有删除按钮）
  final Function(String)? onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getCategoryIcon(category),
                color: AppConstants.primaryColor,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                category,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
              const Spacer(),
              Text(
                '${templates.length}个模板',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppConstants.textSecondaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ...templates.map((template) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: ValueTemplateCard(
                  template: template,
                  compact: true,
                  onToggle: () => onToggle(template.id),
                  onEdit: () => onEdit(template),
                  onDelete: template.isCustom
                      ? () => onDelete?.call(template.id)
                      : null,
                ),
              )),
        ],
      ),
    );
  }

  /// 获取分类图标
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case '政治立场':
        return Icons.account_balance;
      case '社会价值':
        return Icons.group;
      case '经济观念':
        return Icons.trending_up;
      case '文化认同':
        return Icons.language;
      case '环保意识':
        return Icons.eco;
      case '生活方式':
        return Icons.home;
      case '道德观念':
        return Icons.favorite;
      case '教育理念':
        return Icons.school;
      default:
        return Icons.label;
    }
  }
}
