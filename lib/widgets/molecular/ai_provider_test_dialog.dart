// ignore_for_file: unawaited_futures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';
import '../../providers/ai_provider.dart';

/// AI服务测试对话框
class AIProviderTestDialog {
  static Future<void> show(
    BuildContext context,
    AIProvider aiProvider,
    AIProviderModel provider,
  ) async {
    // 显示测试中对话框
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('测试连接'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: 16.h),
            Text('正在测试 ${provider.displayName} 连接...'),
          ],
        ),
      ),
    );

    final result = await aiProvider.testProvider(provider);

    if (context.mounted) {
      Navigator.pop(context); // 关闭测试对话框

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(result ? '测试成功' : '测试失败'),
          content: Text(
            result
                ? '${provider.displayName} 连接正常，可以正常使用。'
                : '${provider.displayName} 连接失败，请检查配置信息。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('确定'),
            ),
          ],
        ),
      );
    }
  }
}
