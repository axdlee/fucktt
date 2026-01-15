// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';
import '../atomic/app_card.dart';

/// 导入导出区域组件
///
/// 用于显示配置导入导出功能按钮
class ImportExportSectionWidget extends StatelessWidget {
  const ImportExportSectionWidget({
    super.key,
    required this.onExport,
    required this.onImport,
  });

  /// 导出配置回调
  final VoidCallback onExport;

  /// 导入配置回调
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '配置管理',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppConstants.textPrimaryColor,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onExport,
                  icon: const Icon(Icons.upload),
                  label: const Text('导出配置'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onImport,
                  icon: const Icon(Icons.download),
                  label: const Text('导入配置'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
