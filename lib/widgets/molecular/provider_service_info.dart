// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';
import '../../constants/app_constants.dart';
import 'provider_style_helper.dart';

/// Provider服务信息组件
class ProviderServiceInfo extends StatelessWidget {
  final AIProviderModel provider;

  const ProviderServiceInfo({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppConstants.backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        children: [
          _buildInfoRow('服务地址', ProviderStyleHelper.maskUrl(provider.baseUrl)),
          _buildInfoRow(
              'API密钥', ProviderStyleHelper.maskApiKey(provider.apiKey)),
          if (provider.description != null)
            _buildInfoRow('描述', provider.description!),
          _buildInfoRow(
              '创建时间', ProviderStyleHelper.formatDateTime(provider.createdAt)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60.w,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppConstants.textTertiaryColor,
              ),
            ),
          ),
          Text(
            ': ',
            style: TextStyle(
              fontSize: 12.sp,
              color: AppConstants.textTertiaryColor,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
