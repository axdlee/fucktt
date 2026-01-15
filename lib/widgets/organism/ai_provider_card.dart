// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';
import '../atomic/app_card.dart';
import '../molecular/provider_card_header.dart';
import '../molecular/provider_service_info.dart';
import '../molecular/provider_models_info.dart';
import '../molecular/provider_action_buttons.dart';

/// AI服务提供商卡片组件
///
/// 显示AI服务提供商的详细信息，包括：
/// - 服务商图标、名称、状态
/// - 服务地址和API密钥
/// - 支持的AI模型列表
/// - 操作按钮（测试、编辑、删除、优先级调整等）
class AIProviderCard extends StatelessWidget {
  final AIProviderModel provider;
  final bool isHealthy;
  final bool isLoading;
  final VoidCallback? onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTest;
  final Function(int)? onPriorityChanged;

  const AIProviderCard({
    super.key,
    required this.provider,
    required this.isHealthy,
    this.isLoading = false,
    this.onToggle,
    this.onEdit,
    this.onDelete,
    this.onTest,
    this.onPriorityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      clipContent: true,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 头部信息
            ProviderCardHeader(
              provider: provider,
              isHealthy: isHealthy,
              isLoading: isLoading,
              onToggle: onToggle,
            ),

            SizedBox(height: 12.h),

            // 服务信息
            ProviderServiceInfo(provider: provider),

            if (provider.enabled) ...[
              SizedBox(height: 12.h),

              // 模型信息
              ProviderModelsInfo(provider: provider),

              SizedBox(height: 12.h),

              // 操作按钮
              ProviderActionButtons(
                provider: provider,
                onTest: onTest,
                onEdit: onEdit,
                onDelete: onDelete,
                onPriorityChanged: onPriorityChanged,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
