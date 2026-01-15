// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../services/ocr/ocr_service_status.dart';
import '../atomic/app_card.dart';
import '../../constants/app_constants.dart';
import '../atomic/ocr_status_item.dart';

/// OCR状态概览卡片
class OCRStatusOverviewCard extends StatelessWidget {
  final OCRServiceStatus status;

  const OCRStatusOverviewCard({
    super.key,
    required this.status,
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
                Icons.assessment,
                color: AppConstants.primaryColor,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'OCR服务状态',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          OCRStatusItem(
            label: '📊 整体状态',
            value: status.statusSummary,
            color: status.hasAnyService
                ? AppConstants.successColor
                : AppConstants.errorColor,
          ),
          OCRStatusItem(
            label: '🌍 环境检测',
            value: status.isInChina ? '中国大陆' : '海外',
            color: status.isInChina
                ? AppConstants.warningColor
                : AppConstants.primaryColor,
          ),
          OCRStatusItem(
            label: '🎯 当前策略',
            value: status.currentStrategy.displayName,
            color: AppConstants.primaryColor,
          ),
          OCRStatusItem(
            label: '🤖 Google ML Kit',
            value: status.googleMLKitAvailable ? '可用' : '不可用',
            color: status.googleMLKitAvailable
                ? AppConstants.successColor
                : AppConstants.errorColor,
          ),
          OCRStatusItem(
            label: '🇨🇳 国产OCR',
            value: status.chineseOCRAvailable ? '可用' : '不可用',
            color: status.chineseOCRAvailable
                ? AppConstants.successColor
                : AppConstants.errorColor,
          ),
        ],
      ),
    );
  }
}
