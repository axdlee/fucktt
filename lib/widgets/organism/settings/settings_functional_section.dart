// ignore_for_file: prefer_final_locals, use_build_context_synchronously
// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../constants/app_constants.dart';
import '../../../providers/app_provider.dart';
import '../../atomic/app_card.dart';

/// 功能设置区域组件
class SettingsFunctionalSection extends StatelessWidget {
  const SettingsFunctionalSection({super.key});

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
              _buildNotificationSwitch(appProvider),
              _buildFloatingButtonSwitch(appProvider),
              _buildContentCaptureSwitch(context, appProvider),
              _buildHapticFeedbackSwitch(appProvider),
              _buildAutoStartSwitch(appProvider),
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
          Icons.settings_outlined,
          color: AppConstants.primaryColor,
          size: 24.sp,
        ),
        SizedBox(width: 8.w),
        Text(
          '功能设置',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationSwitch(AppProvider appProvider) {
    return SwitchListTile(
      secondary: Icon(Icons.notifications_outlined, size: 20.sp),
      title: Text('通知', style: TextStyle(fontSize: 14.sp)),
      subtitle: Text('接收应用通知和提醒',
          style: TextStyle(
              fontSize: 12.sp, color: AppConstants.textSecondaryColor)),
      value: appProvider.appSettings.enableNotifications,
      onChanged: (value) async {
        await appProvider.toggleNotifications();
      },
    );
  }

  Widget _buildFloatingButtonSwitch(AppProvider appProvider) {
    return SwitchListTile(
      secondary: Icon(Icons.touch_app_outlined, size: 20.sp),
      title: Text('悬浮按钮', style: TextStyle(fontSize: 14.sp)),
      subtitle: Text('显示应用悬浮操作按钮',
          style: TextStyle(
              fontSize: 12.sp, color: AppConstants.textSecondaryColor)),
      value: appProvider.appSettings.enableFloatingButton,
      onChanged: (value) async {
        await appProvider.toggleFloatingButton();
      },
    );
  }

  Widget _buildContentCaptureSwitch(
      BuildContext context, AppProvider appProvider) {
    return SwitchListTile(
      secondary: Icon(Icons.visibility_outlined, size: 20.sp),
      title: Text('内容捕获', style: TextStyle(fontSize: 14.sp)),
      subtitle: Text('自动捕获并分析今日头条内容',
          style: TextStyle(
              fontSize: 12.sp, color: AppConstants.textSecondaryColor)),
      value: appProvider.isContentCaptureActive,
      onChanged: (value) async {
        if (value) {
          final success = await appProvider.startContentCapture();
          if (!success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('开启内容捕获失败，请检查权限'),
                backgroundColor: AppConstants.errorColor,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        } else {
          await appProvider.stopContentCapture();
        }
      },
    );
  }

  Widget _buildHapticFeedbackSwitch(AppProvider appProvider) {
    return SwitchListTile(
      secondary: Icon(Icons.vibration_outlined, size: 20.sp),
      title: Text('触觉反馈', style: TextStyle(fontSize: 14.sp)),
      subtitle: Text('操作时提供触觉反馈',
          style: TextStyle(
              fontSize: 12.sp, color: AppConstants.textSecondaryColor)),
      value: appProvider.appSettings.enableHapticFeedback,
      onChanged: (value) async {
        final newSettings =
            appProvider.appSettings.copyWith(enableHapticFeedback: value);
        await appProvider.updateAppSettings(newSettings);
      },
    );
  }

  Widget _buildAutoStartSwitch(AppProvider appProvider) {
    return SwitchListTile(
      secondary: Icon(Icons.power_settings_new_outlined, size: 20.sp),
      title: Text('开机自启', style: TextStyle(fontSize: 14.sp)),
      subtitle: Text('系统启动时自动运行应用',
          style: TextStyle(
              fontSize: 12.sp, color: AppConstants.textSecondaryColor)),
      value: appProvider.appSettings.enableAutoStart,
      onChanged: (value) async {
        final newSettings =
            appProvider.appSettings.copyWith(enableAutoStart: value);
        await appProvider.updateAppSettings(newSettings);
      },
    );
  }
}
