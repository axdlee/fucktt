// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/value_template_model.dart';
import '../../constants/app_constants.dart';
import '../atomic/app_card.dart';
import '../atomic/value_category_chip.dart';
import '../atomic/value_keywords_list.dart';
import '../atomic/value_weight_slider.dart';

/// 价值观模板卡片组件
class ValueTemplateCard extends StatelessWidget {
  final ValueTemplateModel template;
  final bool compact;
  final VoidCallback? onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final Function(double)? onWeightChanged;

  const ValueTemplateCard({
    super.key,
    required this.template,
    this.compact = false,
    this.onToggle,
    this.onEdit,
    this.onDelete,
    this.onWeightChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _buildCompactCard();
    } else {
      return _buildFullCard();
    }
  }

  /// 构建完整卡片
  Widget _buildFullCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 头部信息
          Row(
            children: [
              // 启用开关
              Switch(
                value: template.enabled,
                onChanged: (_) => onToggle?.call(),
                activeThumbColor: AppConstants.primaryColor,
              ),

              SizedBox(width: 12.w),

              // 标题和描述
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: template.enabled
                            ? AppConstants.textPrimaryColor
                            : AppConstants.textTertiaryColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      template.description,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: template.enabled
                            ? AppConstants.textSecondaryColor
                            : AppConstants.textTertiaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              // 操作按钮
              _buildActionButtons(),
            ],
          ),

          SizedBox(height: 12.h),

          // 分类标签
          ValueCategoryChip(category: template.category),

          if (template.enabled) ...[
            SizedBox(height: 12.h),

            // 关键词展示
            ValueKeywordsList(
              keywords: template.keywords,
              negativeKeywords: template.negativeKeywords,
            ),

            SizedBox(height: 12.h),

            // 权重调节
            ValueWeightSlider(
              weight: template.weight,
              onWeightChanged: onWeightChanged,
            ),
          ],
        ],
      ),
    );
  }

  /// 构建紧凑卡片
  Widget _buildCompactCard() {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: template.enabled
            ? AppConstants.cardBackgroundColor
            : AppConstants.backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: template.enabled
              ? AppConstants.primaryColor.withValues(alpha: 0.2)
              : AppConstants.dividerColor,
        ),
      ),
      child: Row(
        children: [
          // 启用开关
          Switch(
            value: template.enabled,
            onChanged: (_) => onToggle?.call(),
            activeThumbColor: AppConstants.primaryColor,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),

          SizedBox(width: 12.w),

          // 内容
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.name,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: template.enabled
                        ? AppConstants.textPrimaryColor
                        : AppConstants.textTertiaryColor,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  template.description,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: template.enabled
                        ? AppConstants.textSecondaryColor
                        : AppConstants.textTertiaryColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // 操作按钮
          if (template.enabled) _buildCompactActionButtons(),
        ],
      ),
    );
  }

  /// 构建操作按钮
  Widget _buildActionButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onEdit != null)
          IconButton(
            icon: Icon(
              Icons.edit_outlined,
              size: 18.sp,
              color: AppConstants.textSecondaryColor,
            ),
            onPressed: onEdit,
            constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
          ),
        if (onDelete != null)
          IconButton(
            icon: Icon(
              Icons.delete_outline,
              size: 18.sp,
              color: AppConstants.errorColor,
            ),
            onPressed: onDelete,
            constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
          ),
      ],
    );
  }

  /// 构建紧凑模式操作按钮
  Widget _buildCompactActionButtons() {
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert,
        size: 16.sp,
        color: AppConstants.textSecondaryColor,
      ),
      onSelected: (value) {
        switch (value) {
          case 'edit':
            onEdit?.call();
            break;
          case 'delete':
            onDelete?.call();
            break;
        }
      },
      itemBuilder: (context) => [
        if (onEdit != null)
          const PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_outlined),
                SizedBox(width: 8),
                Text('编辑'),
              ],
            ),
          ),
        if (onDelete != null)
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline),
                SizedBox(width: 8),
                Text('删除'),
              ],
            ),
          ),
      ],
    );
  }
}
