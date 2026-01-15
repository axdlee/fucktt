// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../atomic/app_card.dart';
import '../../constants/app_constants.dart';

/// OCR测试结果卡片
class OCRTestResultsCard extends StatelessWidget {
  final Map<String, bool> serviceTests;

  const OCRTestResultsCard({
    super.key,
    required this.serviceTests,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.speed,
                color: AppConstants.primaryColor,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                '服务测试结果',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          ...serviceTests.entries.map((entry) {
            final isAvailable = entry.value;
            return ListTile(
              leading: Icon(
                isAvailable ? Icons.check_circle : Icons.error,
                color: isAvailable
                    ? AppConstants.successColor
                    : AppConstants.errorColor,
              ),
              title: Text(entry.key),
              trailing: Text(
                isAvailable ? '✅ 通过' : '❌ 失败',
                style: TextStyle(
                  color: isAvailable
                      ? AppConstants.successColor
                      : AppConstants.errorColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
