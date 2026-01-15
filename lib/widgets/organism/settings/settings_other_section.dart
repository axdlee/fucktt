// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../constants/app_constants.dart';
import '../../atomic/app_card.dart';
import '../../../providers/app_provider.dart';

/// 其他设置区域组件
class SettingsOtherSection extends StatelessWidget {
  final VoidCallback onExportConfig;
  final VoidCallback onImportConfig;
  final VoidCallback onResetSettings;

  const SettingsOtherSection({
    super.key,
    required this.onExportConfig,
    required this.onImportConfig,
    required this.onResetSettings,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          SizedBox(height: 16.h),
          _buildExportTile(context),
          _buildImportTile(context),
          _buildResetTile(context),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          Icons.more_horiz_outlined,
          color: AppConstants.primaryColor,
          size: 24.sp,
        ),
        SizedBox(width: 8.w),
        Text(
          '其他',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildExportTile(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.upload_outlined, size: 20.sp),
      title: Text('导出配置', style: TextStyle(fontSize: 14.sp)),
      subtitle: Text(
        '将应用配置导出为文件',
        style: TextStyle(
          fontSize: 12.sp,
          color: AppConstants.textSecondaryColor,
        ),
      ),
      trailing: Icon(Icons.chevron_right, size: 20.sp),
      onTap: () {
        _showExportDialog(context);
      },
    );
  }

  Widget _buildImportTile(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.download_outlined, size: 20.sp),
      title: Text('导入配置', style: TextStyle(fontSize: 14.sp)),
      subtitle: Text(
        '从文件导入应用配置',
        style: TextStyle(
          fontSize: 12.sp,
          color: AppConstants.textSecondaryColor,
        ),
      ),
      trailing: Icon(Icons.chevron_right, size: 20.sp),
      onTap: () {
        onImportConfig();
        _showDevelopingSnackBar(context);
      },
    );
  }

  Widget _buildResetTile(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.restore_outlined,
          size: 20.sp, color: AppConstants.errorColor),
      title: Text('重置设置',
          style: TextStyle(fontSize: 14.sp, color: AppConstants.errorColor)),
      subtitle: Text(
        '恢复所有设置为默认值',
        style: TextStyle(
          fontSize: 12.sp,
          color: AppConstants.textSecondaryColor,
        ),
      ),
      trailing: Icon(Icons.chevron_right, size: 20.sp),
      onTap: () {
        _showResetDialog(context);
      },
    );
  }

  void _showExportDialog(BuildContext context) {
    final appProvider = context.read<AppProvider>();
    try {
      appProvider.exportConfig();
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

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认重置'),
        content: const Text('这将恢复所有设置为默认值，操作不可撤销。是否继续？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                onResetSettings();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('重置成功'),
                    backgroundColor: AppConstants.successColor,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('重置失败：$e'),
                    backgroundColor: AppConstants.errorColor,
                  ),
                );
              }
            },
            child: const Text('确定',
                style: TextStyle(color: AppConstants.errorColor)),
          ),
        ],
      ),
    );
  }

  void _showDevelopingSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('功能开发中，敬请期待'),
        backgroundColor: AppConstants.infoColor,
      ),
    );
  }
}
