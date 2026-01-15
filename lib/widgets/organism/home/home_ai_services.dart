// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../constants/app_constants.dart';
import '../../../models/ai_provider_model.dart';
import '../../../providers/ai_provider.dart';
import '../../atomic/app_card.dart';

/// 主页AI服务状态区域组件
class HomeAIServices extends StatelessWidget {
  const HomeAIServices({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AIProvider>(
      builder: (context, aiProvider, child) {
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'AI服务状态',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppConstants.textPrimaryColor,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.aiConfig),
                    child: const Text('管理'),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              if (aiProvider.providers.isEmpty)
                _buildEmptyState(context)
              else
                ...aiProvider.providers
                    .take(3)
                    .map((provider) => _AIServiceItem(
                          provider: provider,
                          aiProvider: aiProvider,
                        )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h),
        child: Column(
          children: [
            Icon(
              Icons.smart_toy_outlined,
              size: 48.sp,
              color: AppConstants.textTertiaryColor,
            ),
            SizedBox(height: 8.h),
            Text(
              '暂未配置AI服务',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppConstants.textTertiaryColor,
              ),
            ),
            SizedBox(height: 8.h),
            ElevatedButton(
              onPressed: () => context.push(AppRoutes.aiConfig),
              child: const Text('立即配置'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AIServiceItem extends StatelessWidget {
  final AIProviderModel provider;
  final AIProvider aiProvider;

  const _AIServiceItem({
    required this.provider,
    required this.aiProvider,
  });

  @override
  Widget build(BuildContext context) {
    final isHealthy = aiProvider.healthStatus[provider.id] ?? false;

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color: isHealthy
                  ? AppConstants.successColor
                  : AppConstants.errorColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.displayName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
                if (provider.description != null)
                  Text(
                    provider.description!,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppConstants.textSecondaryColor,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            isHealthy ? '正常' : '异常',
            style: TextStyle(
              fontSize: 12.sp,
              color: isHealthy
                  ? AppConstants.successColor
                  : AppConstants.errorColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
