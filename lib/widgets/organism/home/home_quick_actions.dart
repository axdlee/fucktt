// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/app_constants.dart';
import '../../molecular/quick_action_button.dart';

/// 主页快捷操作区域组件
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '快捷操作',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: QuickActionButton(
                icon: Icons.favorite_outline,
                title: '价值观配置',
                subtitle: '设置个人偏好',
                color: AppConstants.primaryColor,
                onTap: () => context.push(AppRoutes.values),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: QuickActionButton(
                icon: Icons.smart_toy,
                title: 'AI配置',
                subtitle: '管理AI服务',
                color: AppConstants.secondaryColor,
                onTap: () => context.push(AppRoutes.aiConfig),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: QuickActionButton(
                icon: Icons.code_outlined,
                title: 'Prompt管理',
                subtitle: '自定义提示词',
                color: AppConstants.accentColor,
                onTap: () => context.push(AppRoutes.prompts),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: QuickActionButton(
                icon: Icons.history_outlined,
                title: '过滤历史',
                subtitle: '查看分析记录',
                color: AppConstants.warningColor,
                onTap: () => context.push(AppRoutes.filterHistory),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: QuickActionButton(
                icon: Icons.science_outlined,
                title: '功能测试',
                subtitle: '验证系统功能',
                color: Colors.purple,
                onTap: () => context.push(AppRoutes.test),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: QuickActionButton(
                icon: Icons.psychology,
                title: '🔥 模拟测试',
                subtitle: '价值观过滤测试',
                color: Colors.deepOrange,
                onTap: () => context.push(AppRoutes.filterSimulation),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: QuickActionButton(
                icon: Icons.picture_in_picture_alt_outlined,
                title: '悬浮窗测试',
                subtitle: '测试悬浮窗和捕获',
                color: Colors.teal,
                onTap: () => context.push(AppRoutes.floatingWindowTest),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: QuickActionButton(
                icon: Icons.security_outlined,
                title: '权限管理',
                subtitle: '管理应用权限',
                color: Colors.indigo,
                onTap: () => context.push(AppRoutes.settings),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
