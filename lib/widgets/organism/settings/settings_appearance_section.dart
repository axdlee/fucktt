// ignore_for_file: prefer_final_locals, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../constants/app_constants.dart';
import '../../../providers/app_provider.dart';
import '../../atomic/app_card.dart';

/// 外观设置区域组件
class SettingsAppearanceSection extends StatelessWidget {
  const SettingsAppearanceSection({super.key});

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
              _buildThemeModeSelector(context, appProvider),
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
          Icons.palette_outlined,
          color: AppConstants.primaryColor,
          size: 24.sp,
        ),
        SizedBox(width: 8.w),
        Text(
          '外观设置',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildThemeModeSelector(
      BuildContext context, AppProvider appProvider) {
    return ListTile(
      leading: Icon(Icons.dark_mode_outlined, size: 20.sp),
      title: Text('主题模式', style: TextStyle(fontSize: 14.sp)),
      subtitle: Text(
        _getThemeModeText(appProvider.themeMode),
        style: TextStyle(
          fontSize: 12.sp,
          color: AppConstants.textSecondaryColor,
        ),
      ),
      trailing: DropdownButton<ThemeMode>(
        value: appProvider.themeMode,
        underline: const SizedBox(),
        onChanged: (mode) async {
          if (mode != null) {
            await appProvider.setThemeMode(mode);
            _showThemeChangedSnackBar(context, mode);
          }
        },
        items: _buildThemeModeItems(),
      ),
    );
  }

  List<DropdownMenuItem<ThemeMode>> _buildThemeModeItems() {
    return [
      DropdownMenuItem(
        value: ThemeMode.system,
        child: Text('跟随系统', style: TextStyle(fontSize: 12.sp)),
      ),
      DropdownMenuItem(
        value: ThemeMode.light,
        child: Text('浅色模式', style: TextStyle(fontSize: 12.sp)),
      ),
      DropdownMenuItem(
        value: ThemeMode.dark,
        child: Text('深色模式', style: TextStyle(fontSize: 12.sp)),
      ),
    ];
  }

  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return '跟随系统';
      case ThemeMode.light:
        return '浅色模式';
      case ThemeMode.dark:
        return '深色模式';
    }
  }

  void _showThemeChangedSnackBar(BuildContext context, ThemeMode mode) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('主题模式已设置为${_getThemeModeText(mode)}'),
        backgroundColor: AppConstants.successColor,
        duration: const Duration(seconds: 1),
      ),
    );
  }
}
