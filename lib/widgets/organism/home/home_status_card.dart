// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../constants/app_constants.dart';
import '../../../providers/app_provider.dart';
import '../../../providers/ai_provider.dart';
import '../../../providers/values_provider.dart';
import '../../../providers/content_provider.dart';
import '../../atomic/app_card.dart';

/// 主页状态概览卡片组件
class HomeStatusCard extends StatelessWidget {
  const HomeStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer4<AppProvider, AIProvider, ValuesProvider, ContentProvider>(
      builder: (context, appProvider, aiProvider, valuesProvider,
          contentProvider, child) {
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 16.h),
              _buildFirstRow(context, aiProvider, valuesProvider),
              SizedBox(height: 12.h),
              _buildSecondRow(context, contentProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          Icons.dashboard_outlined,
          color: AppConstants.primaryColor,
          size: 24.sp,
        ),
        SizedBox(width: 8.w),
        Text(
          '状态概览',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildFirstRow(
    BuildContext context,
    AIProvider aiProvider,
    ValuesProvider valuesProvider,
  ) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => context.push(AppRoutes.aiConfig),
            child: _buildStatusItem(
              icon: Icons.smart_toy_outlined,
              title: 'AI服务',
              value:
                  '${aiProvider.healthyProviders.length}/${aiProvider.providers.length}',
              subtitle: '可用/总数',
              color: aiProvider.hasAvailableServices
                  ? AppConstants.successColor
                  : AppConstants.errorColor,
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: GestureDetector(
            onTap: () => context.push(AppRoutes.values),
            child: _buildStatusItem(
              icon: Icons.favorite_outline,
              title: '价值观模板',
              value: valuesProvider.enabledTemplates.length.toString(),
              subtitle: '已启用',
              color: AppConstants.primaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSecondRow(
      BuildContext context, ContentProvider contentProvider) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => context.push(AppRoutes.filterHistory),
            child: _buildStatusItem(
              icon: Icons.analytics_outlined,
              title: '今日分析',
              value: contentProvider.totalAnalyzed.toString(),
              subtitle: '条内容',
              color: AppConstants.infoColor,
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: GestureDetector(
            onTap: () => context.push(AppRoutes.filterHistory),
            child: _buildStatusItem(
              icon: Icons.block_outlined,
              title: '过滤效率',
              value:
                  '${(contentProvider.filterEfficiency * 100).toStringAsFixed(1)}%',
              subtitle: '拦截率',
              color: AppConstants.warningColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusItem({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 32.sp),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 12.sp,
            color: AppConstants.textSecondaryColor,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 10.sp,
            color: AppConstants.textTertiaryColor,
          ),
        ),
      ],
    );
  }
}
