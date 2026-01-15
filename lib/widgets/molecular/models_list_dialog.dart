// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';
import '../../constants/app_constants.dart';

/// 模型列表对话框
class ModelsListDialog extends StatelessWidget {
  final AIProviderModel provider;

  const ModelsListDialog({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${provider.displayName} 支持的模型'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: provider.supportedModels.length,
          itemBuilder: (context, index) {
            final model = provider.supportedModels[index];
            return ListTile(
              leading: Icon(
                Icons.model_training,
                color: AppConstants.primaryColor,
                size: 20.sp,
              ),
              title: Text(
                model.displayName,
                style: TextStyle(fontSize: 14.sp),
              ),
              subtitle: Text(
                model.modelId,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppConstants.textSecondaryColor,
                ),
              ),
              dense: true,
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('关闭'),
        ),
      ],
    );
  }
}
