// ignore_for_file: prefer_const_constructors, prefer_const_declarations, prefer_final_locals, prefer_final_fields, unawaited_futures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/app_constants.dart';
import '../providers/app_provider.dart';
import '../widgets/organism/settings/settings_appearance_section.dart';
import '../widgets/organism/settings/settings_functional_section.dart';
import '../widgets/organism/settings/settings_privacy_section.dart';
import '../widgets/organism/settings/settings_permission_section.dart';
import '../widgets/organism/settings/settings_other_section.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: AppConstants.backgroundColor,
      body: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                // 外观设置
                SettingsAppearanceSection(),

                SizedBox(height: 16.h),

                // 功能设置
                SettingsFunctionalSection(),

                SizedBox(height: 16.h),

                // 隐私设置
                SettingsPrivacySection(),

                SizedBox(height: 16.h),

                // 权限设置
                const SettingsPermissionSection(),

                SizedBox(height: 16.h),

                // 其他设置
                SettingsOtherSection(
                  onExportConfig: () => _exportConfig(appProvider),
                  onImportConfig: _importConfig,
                  onResetSettings: () => appProvider.resetToDefault(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 导出配置
  void _exportConfig(AppProvider appProvider) async {
    try {
      appProvider.exportConfig();

      // 显示导出成功消息
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('配置导出成功'),
          backgroundColor: AppConstants.successColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('导出失败：$e'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  /// 导入配置
  void _importConfig() {
    // 这里应该实现文件选择和导入逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('功能开发中，敬请期待'),
        backgroundColor: AppConstants.infoColor,
      ),
    );
  }
}
