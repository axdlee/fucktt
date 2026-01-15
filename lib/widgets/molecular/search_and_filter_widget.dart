// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';

/// 搜索和筛选栏组件
///
/// 用于显示搜索框和分类筛选器
class SearchAndFilterWidget extends StatelessWidget {
  const SearchAndFilterWidget({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.selectedCategory,
    required this.onSearchChanged,
    required this.onCategoryChanged,
  });

  /// 搜索控制器
  final TextEditingController searchController;

  /// 当前搜索查询
  final String searchQuery;

  /// 当前选中的分类
  final String selectedCategory;

  /// 搜索内容变化回调
  final ValueChanged<String> onSearchChanged;

  /// 分类选择变化回调
  final ValueChanged<String> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          // 搜索框
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: '搜索价值观模板...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(color: AppConstants.dividerColor),
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            ),
            onChanged: onSearchChanged,
          ),

          SizedBox(height: 12.h),

          // 分类筛选
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                '全部',
                ...AppConstants.valueCategories,
              ].map((category) {
                final isSelected = selectedCategory == category;
                return Padding(
                  padding: EdgeInsets.only(right: 8.w),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      onCategoryChanged(category);
                    },
                    backgroundColor: Colors.white,
                    selectedColor:
                        AppConstants.primaryColor.withValues(alpha: 0.1),
                    checkmarkColor: AppConstants.primaryColor,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
