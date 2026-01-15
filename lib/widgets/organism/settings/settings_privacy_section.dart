// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../constants/app_constants.dart';
import '../../../providers/app_provider.dart';
import '../../atomic/app_card.dart';

/// 隐私设置区域组件
class SettingsPrivacySection extends StatelessWidget {
  const SettingsPrivacySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 16.h),
              _buildDataCollectionSwitch(appProvider),
              _buildAnalyticsSwitch(appProvider),
              _buildCrashReportingSwitch(appProvider),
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
          Icons.privacy_tip_outlined,
          color: AppConstants.primaryColor,
          size: 24.sp,
        ),
        SizedBox(width: 8.w),
        Text(
          '隐私设置',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildDataCollectionSwitch(AppProvider appProvider) {
    return SwitchListTile(
      secondary: Icon(Icons.analytics_outlined, size: 20.sp),
      title: Text('数据收集', style: TextStyle(fontSize: 14.sp)),
      subtitle: Text('允许收集使用数据用于改进服务',
          style: TextStyle(
              fontSize: 12.sp, color: AppConstants.textSecondaryColor)),
      value: appProvider.privacySettings.enableDataCollection,
      onChanged: (value) async {
        final newSettings =
            appProvider.privacySettings.copyWith(enableDataCollection: value);
        await appProvider.updatePrivacySettings(newSettings);
      },
    );
  }

  Widget _buildAnalyticsSwitch(AppProvider appProvider) {
    return SwitchListTile(
      secondary: Icon(Icons.insights_outlined, size: 20.sp),
      title: Text('统计分析', style: TextStyle(fontSize: 14.sp)),
      subtitle: Text('允许发送匿名的使用统计数据',
          style: TextStyle(
              fontSize: 12.sp, color: AppConstants.textSecondaryColor)),
      value: appProvider.privacySettings.enableAnalytics,
      onChanged: (value) async {
        final newSettings =
            appProvider.privacySettings.copyWith(enableAnalytics: value);
        await appProvider.updatePrivacySettings(newSettings);
      },
    );
  }

  Widget _buildCrashReportingSwitch(AppProvider appProvider) {
    return SwitchListTile(
      secondary: Icon(Icons.bug_report_outlined, size: 20.sp),
      title: Text('崩溃报告', style: TextStyle(fontSize: 14.sp)),
      subtitle: Text('自动发送崩溃报告帮助改进应用',
          style: TextStyle(
              fontSize: 12.sp, color: AppConstants.textSecondaryColor)),
      value: appProvider.privacySettings.enableCrashReporting,
      onChanged: (value) async {
        final newSettings =
            appProvider.privacySettings.copyWith(enableCrashReporting: value);
        await appProvider.updatePrivacySettings(newSettings);
      },
    );
  }
}
