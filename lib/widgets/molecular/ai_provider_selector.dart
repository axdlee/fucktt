// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';

/// AI服务提供商选择器组件
class AIProviderSelector extends StatelessWidget {
  final String selectedProvider;
  final ValueChanged<String?> onProviderChanged;

  const AIProviderSelector({
    super.key,
    required this.selectedProvider,
    required this.onProviderChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'AI服务商',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppConstants.textPrimaryColor,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
          decoration: BoxDecoration(
            border: Border.all(color: AppConstants.dividerColor),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: DropdownButton<String>(
            value: selectedProvider,
            isExpanded: true,
            underline: const SizedBox(),
            onChanged: onProviderChanged,
            items: AppConstants.supportedAIProviders.entries.map((entry) {
              return DropdownMenuItem(
                value: entry.key,
                child: Row(
                  children: [
                    Icon(
                      _getProviderIcon(entry.key),
                      color: _getProviderColor(entry.key),
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppConstants.textPrimaryColor,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// 获取服务商图标
  IconData _getProviderIcon(String provider) {
    switch (provider) {
      case 'openai':
        return Icons.psychology;
      case 'deepseek':
        return Icons.auto_awesome;
      case 'anthropic':
        return Icons.smart_toy;
      case 'google':
        return Icons.g_translate;
      case 'alibaba':
        return Icons.cloud;
      case 'siliconflow':
        return Icons.memory;
      case 'baidu':
        return Icons.language;
      default:
        return Icons.extension;
    }
  }

  /// 获取服务商颜色
  Color _getProviderColor(String provider) {
    switch (provider) {
      case 'openai':
        return Colors.green;
      case 'deepseek':
        return Colors.blue;
      case 'anthropic':
        return Colors.orange;
      case 'google':
        return Colors.purple;
      case 'alibaba':
        return Colors.cyan;
      case 'siliconflow':
        return Colors.pink;
      case 'baidu':
        return Colors.red;
      default:
        return AppConstants.textTertiaryColor;
    }
  }
}
