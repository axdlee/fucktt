// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../services/ocr/ocr_service_status.dart';
import '../atomic/app_card.dart';
import '../../constants/app_constants.dart';
import '../atomic/ocr_provider_item.dart';

/// OCR服务商状态卡片
class OCRServiceProvidersCard extends StatelessWidget {
  final OCRServiceStatus? status;

  const OCRServiceProvidersCard({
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
                Icons.cloud_queue,
                color: AppConstants.primaryColor,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                '服务提供商',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          OCRProviderItem(
            name: 'Google ML Kit',
            description: '🤖 免费离线识别',
            available: status?.googleMLKitAvailable ?? false,
            note: '需要Google Play服务支持',
          ),
          OCRProviderItem(
            name: '百度OCR',
            description: '🇨🇳 每月免费1000次',
            available: true,
            note: '中文识别效果好，免费额度充足',
          ),
          OCRProviderItem(
            name: '腾讯OCR',
            description: '🏢 企业级服务',
            available: true,
            note: '稳定性好，适合大规模使用',
          ),
          OCRProviderItem(
            name: '阿里云OCR',
            description: '⚡ 识别速度快',
            available: true,
            note: 'API丰富，功能全面',
          ),
        ],
      ),
    );
  }
}
