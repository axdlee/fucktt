// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, use_build_context_synchronously, prefer_final_locals
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:developer';

import '../../../constants/app_constants.dart';
import '../../atomic/app_card.dart';
import '../../../services/permission_service.dart';
import '../../../services/permission_type.dart' as perm;

/// 权限设置区域组件
class SettingsPermissionSection extends StatefulWidget {
  const SettingsPermissionSection({super.key});

  @override
  State<SettingsPermissionSection> createState() =>
      _SettingsPermissionSectionState();
}

class _SettingsPermissionSectionState extends State<SettingsPermissionSection> {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          SizedBox(height: 16.h),
          _buildPermissionsList(),
          SizedBox(height: 16.h),
          _buildRequestAllButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          Icons.security_outlined,
          color: AppConstants.primaryColor,
          size: 24.sp,
        ),
        SizedBox(width: 8.w),
        Text(
          '权限设置',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionsList() {
    return FutureBuilder<Map<perm.PermissionType, bool>>(
      future: PermissionService().checkAllPermissions(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final permissions = snapshot.data!;
        final requiredPermissions =
            PermissionService().getRequiredPermissions();

        return Column(
          children: requiredPermissions.map((type) {
            final isGranted = permissions[type] ?? false;
            final isRequired = PermissionService().isPermissionRequired(type);

            return ListTile(
              leading: Icon(
                isGranted
                    ? Icons.check_circle_outlined
                    : Icons.error_outline_outlined,
                size: 20.sp,
                color: isGranted
                    ? AppConstants.successColor
                    : (isRequired
                        ? AppConstants.errorColor
                        : AppConstants.warningColor),
              ),
              title: Text(
                PermissionService().getPermissionName(type),
                style: TextStyle(fontSize: 14.sp),
              ),
              subtitle: Text(
                PermissionService().getPermissionDescription(type),
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppConstants.textSecondaryColor,
                ),
              ),
              trailing: isGranted
                  ? Icon(Icons.check_circle,
                      color: AppConstants.successColor, size: 20.sp)
                  : ElevatedButton(
                      onPressed: () => _handlePermissionRequest(type),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 6.h),
                        textStyle: TextStyle(fontSize: 12.sp),
                      ),
                      child: const Text('授权'),
                    ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildRequestAllButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _handleRequestAllPermissions,
        icon: const Icon(Icons.security),
        label: const Text('一键授权所有权限'),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          textStyle: TextStyle(fontSize: 14.sp),
        ),
      ),
    );
  }

  Future<void> _handlePermissionRequest(perm.PermissionType type) async {
    bool granted = false;

    try {
      granted = await PermissionService().requestPermission(type);

      if (granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${PermissionService().getPermissionName(type)}授权成功'),
            backgroundColor: AppConstants.successColor,
            duration: const Duration(seconds: 1),
          ),
        );
        setState(() {});
      } else {
        _showPermissionDeniedDialog(type);
      }
    } catch (e) {
      log('请求权限失败: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('请求权限失败：$e'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  Future<void> _handleRequestAllPermissions() async {
    try {
      final results = await PermissionService().requestAllPermissions();

      int grantedCount = 0;
      int totalCount = results.length;

      results.forEach((type, granted) {
        if (granted) grantedCount++;
      });

      if (grantedCount == totalCount) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('所有权限授权成功'),
            backgroundColor: AppConstants.successColor,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已授权 $grantedCount/$totalCount 个权限'),
            backgroundColor: AppConstants.warningColor,
            duration: const Duration(seconds: 2),
          ),
        );
      }

      setState(() {});
    } catch (e) {
      log('一键授权失败: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('授权失败：$e'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  void _showPermissionDeniedDialog(perm.PermissionType type) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_outlined,
                color: AppConstants.warningColor),
            const SizedBox(width: 8),
            const Text('权限未授权'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '需要${PermissionService().getPermissionName(type)}权限才能正常使用此功能。',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            Text(
              PermissionService().getPermissionDescription(type),
              style: TextStyle(
                fontSize: 12,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _openSystemSettings(type);
            },
            child: const Text('去设置'),
          ),
        ],
      ),
    );
  }

  Future<void> _openSystemSettings(perm.PermissionType type) async {
    try {
      switch (type) {
        case perm.PermissionType.accessibility:
          await PermissionService().openAccessibilitySettings();
          break;
        case perm.PermissionType.overlay:
          await PermissionService().openOverlaySettings();
          break;
        default:
          await PermissionService().openAppSettings();
          break;
      }
    } catch (e) {
      log('打开系统设置失败: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('打开设置失败：$e'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }
}
