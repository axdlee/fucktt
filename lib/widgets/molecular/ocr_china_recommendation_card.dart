// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../atomic/app_card.dart';
import '../../constants/app_constants.dart';

/// OCR国内使用建议卡片
class OCRChinaRecommendationCard extends StatelessWidget {
  const OCRChinaRecommendationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: AppConstants.warningColor,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                '国内使用建议',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppConstants.warningColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: AppConstants.warningColor.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '⚠️ Google ML Kit在国内的问题：',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.warningColor,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  '• 需要Google Play服务支持\n'
                  '• 模型下载可能失败\n'
                  '• 网络连接不稳定\n'
                  '• 部分国产手机不兼容',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppConstants.textSecondaryColor,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppConstants.successColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: AppConstants.successColor.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '✅ 推荐使用国产OCR服务：',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.successColor,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  '• 百度OCR - 免费额度充足，识别准确\n'
                  '• 腾讯OCR - 企业级稳定性\n'
                  '• 阿里云OCR - 速度快，API丰富\n'
                  '• 科大讯飞OCR - 本土化程度高',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppConstants.textSecondaryColor,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
