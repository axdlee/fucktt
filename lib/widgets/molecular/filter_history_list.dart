// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../atomic/app_card.dart';
import '../../constants/app_constants.dart';
import 'filter_history_card.dart';
import 'filter_detail_dialog.dart';

/// 过滤历史列表组件
class FilterHistoryList extends StatelessWidget {
  final List<Map<String, dynamic>> history;
  final String selectedFilter;
  final String selectedSort;

  // 常量样式
  static const double _kItemSpacing = 12.0;
  static const double _kHeaderSpacing = 16.0;

  const FilterHistoryList({
    super.key,
    required this.history,
    required this.selectedFilter,
    required this.selectedSort,
  });

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return AppCard(
        child: Column(
          children: [
            SizedBox(height: 40.h),
            Icon(
              Icons.history_outlined,
              size: 64.sp,
              color: AppConstants.textTertiaryColor,
            ),
            SizedBox(height: 16.h),
            Text(
              '暂无过滤历史',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppConstants.textSecondaryColor,
              ),
            ),
            SizedBox(height: 40.h),
          ],
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.history_outlined,
                color: AppConstants.primaryColor,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                '过滤历史',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
              const Spacer(),
              Text(
                '当前: $selectedFilter | $selectedSort',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppConstants.textSecondaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: _kHeaderSpacing.h),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: history.length,
            separatorBuilder: (context, index) =>
                SizedBox(height: _kItemSpacing.h),
            itemBuilder: (context, index) {
              final item = history[index];
              return FilterHistoryCard(
                item: item,
                onShowDetail: () => _showDetailDialog(context, item),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => FilterDetailDialog(item: item),
    );
  }
}
