// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';
import '../atomic/app_card.dart';
import 'service_detail_item.dart';

/// 服务详情组件
/// 显示所有AI服务的详细信息列表
class ServiceDetails extends StatelessWidget {
  final Map<String, dynamic> services;
  final VoidCallback onLoadBalanceConfig;

  const ServiceDetails({
    super.key,
    required this.services,
    required this.onLoadBalanceConfig,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '服务详情',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
              TextButton.icon(
                onPressed: onLoadBalanceConfig,
                icon: Icon(Icons.tune, size: 16.sp),
                label: Text('负载均衡', style: TextStyle(fontSize: 12.sp)),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          if (services.isEmpty)
            Text(
              '暂无服务信息',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppConstants.textTertiaryColor,
              ),
            )
          else
            ...services.entries.map((entry) {
              final serviceInfo = entry.value as Map<String, dynamic>;
              return ServiceDetailItem(
                name: serviceInfo['name'] as String,
                healthy: serviceInfo['healthy'] as bool,
                enabled: serviceInfo['enabled'] as bool,
                priority: serviceInfo['priority'] as int,
                lastCheck: serviceInfo['lastCheck'] as String?,
              );
            }),
        ],
      ),
    );
  }
}
