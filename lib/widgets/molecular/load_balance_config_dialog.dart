// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';

/// 负载均衡配置对话框
/// 显示智能负载均衡的策略说明
class LoadBalanceConfigDialog extends StatelessWidget {
  const LoadBalanceConfigDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const LoadBalanceConfigDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('负载均衡配置'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '智能负载均衡策略',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppConstants.textPrimaryColor,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              '系统会根据以下规则自动选择AI服务：',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppConstants.textSecondaryColor,
              ),
            ),
            SizedBox(height: 16.h),
            _StrategyItem(
              icon: Icons.priority_high,
              title: '优先级优先',
              description: '优先使用高优先级（数字小）的服务',
            ),
            SizedBox(height: 12.h),
            _StrategyItem(
              icon: Icons.health_and_safety,
              title: '健康状态检查',
              description: '只使用健康状态良好的服务',
            ),
            SizedBox(height: 12.h),
            _StrategyItem(
              icon: Icons.sync_alt,
              title: '自动故障转移',
              description: '服务不可用时自动切换到下一个可用服务',
            ),
            SizedBox(height: 12.h),
            _StrategyItem(
              icon: Icons.autorenew,
              title: '定期健康检查',
              description: '系统会定期检查所有服务的健康状态',
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppConstants.infoColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppConstants.infoColor,
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      '提示：在AI服务卡片中调整优先级可以控制服务使用顺序',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppConstants.infoColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('关闭'),
        ),
      ],
    );
  }
}

/// 策略项
class _StrategyItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _StrategyItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: AppConstants.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            icon,
            color: AppConstants.primaryColor,
            size: 20.sp,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppConstants.textSecondaryColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
