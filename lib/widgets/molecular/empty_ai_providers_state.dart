// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 空AI服务状态组件
class EmptyAIProvidersState extends StatelessWidget {
  final VoidCallback onAddProvider;

  const EmptyAIProvidersState({
    super.key,
    required this.onAddProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.smart_toy_outlined,
            size: 64.sp,
            color: AppConstants.textTertiaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            '暂无AI服务',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w500,
              color: AppConstants.textSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '添加AI服务以开始使用智能内容分析功能',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppConstants.textTertiaryColor,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          ElevatedButton.icon(
            onPressed: onAddProvider,
            icon: const Icon(Icons.add),
            label: const Text('添加AI服务'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            ),
          ),
        ],
      ),
    );
  }
}
