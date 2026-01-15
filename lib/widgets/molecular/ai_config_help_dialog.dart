// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';

/// AI配置帮助对话框
class AIConfigHelpDialog extends StatelessWidget {
  const AIConfigHelpDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AIConfigHelpDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('AI服务配置帮助'),
      content: const SingleChildScrollView(
        child: Text(
          'AI服务配置帮助：\n\n'
          '1. 添加AI服务\n'
          '   - 支持OpenAI、DeepSeek等主流AI服务\n'
          '   - 需要提供API密钥和基础URL\n\n'
          '2. 服务管理\n'
          '   - 可以启用/禁用服务\n'
          '   - 调整服务优先级\n'
          '   - 测试服务连接状态\n\n'
          '3. 智能负载均衡\n'
          '   - 系统会自动选择最佳可用服务\n'
          '   - 支持故障转移\n'
          '   - 定期健康检查\n\n'
          '注意事项：\n'
          '• 确保API密钥有效且有足够额度\n'
          '• 建议配置多个服务以提高可用性\n'
          '• 定期检查服务状态',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('了解'),
        ),
      ],
    );
  }
}
