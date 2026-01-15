// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';
import '../atomic/app_card.dart';
import 'keywords_list_widget.dart';

/// 黑白名单管理区域组件
///
/// 用于显示黑名单和白名单两个关键词列表
class BlackWhiteListSectionWidget extends StatelessWidget {
  const BlackWhiteListSectionWidget({
    super.key,
    required this.blacklist,
    required this.whitelist,
    required this.onBlacklistAdd,
    required this.onBlacklistRemove,
    required this.onWhitelistAdd,
    required this.onWhitelistRemove,
  });

  /// 黑名单关键词
  final List<String> blacklist;

  /// 白名单关键词
  final List<String> whitelist;

  /// 添加黑名单关键词回调
  final Function(String) onBlacklistAdd;

  /// 移除黑名单关键词回调
  final Function(String) onBlacklistRemove;

  /// 添加白名单关键词回调
  final Function(String) onWhitelistAdd;

  /// 移除白名单关键词回调
  final Function(String) onWhitelistRemove;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '黑白名单管理',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppConstants.textPrimaryColor,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: KeywordsListWidget(
                  title: '黑名单',
                  keywords: blacklist,
                  color: AppConstants.errorColor,
                  onAdd: onBlacklistAdd,
                  onRemove: onBlacklistRemove,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: KeywordsListWidget(
                  title: '白名单',
                  keywords: whitelist,
                  color: AppConstants.successColor,
                  onAdd: onWhitelistAdd,
                  onRemove: onWhitelistRemove,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
