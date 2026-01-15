// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';
import '../../constants/app_constants.dart';

/// 模型信息显示组件
class ModelInfoDisplay extends StatelessWidget {
  final ModelConfig? modelConfig;

  const ModelInfoDisplay({super.key, this.modelConfig});

  @override
  Widget build(BuildContext context) {
    if (modelConfig == null) return const SizedBox.shrink();

    return Container(
      margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppConstants.backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppConstants.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('模型ID', modelConfig!.modelId),
          if (modelConfig!.description != null) ...[
            SizedBox(height: 8.h),
            _buildInfoRow('描述', modelConfig!.description!),
          ],
          SizedBox(height: 8.h),
          _buildInfoRow('Temperature', '${modelConfig!.temperature}'),
          SizedBox(height: 8.h),
          _buildInfoRow('Max Tokens', '${modelConfig!.maxTokens}'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100.w,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppConstants.textSecondaryColor,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppConstants.textPrimaryColor,
            ),
          ),
        ),
      ],
    );
  }
}
