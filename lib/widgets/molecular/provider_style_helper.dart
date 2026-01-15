// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/ai_provider_model.dart';

/// Provider样式工具类
class ProviderStyleHelper {
  /// 获取服务商图标
  static IconData getProviderIcon(AIProviderModel provider) {
    switch (provider.name.toLowerCase()) {
      case 'openai':
        return Icons.psychology;
      case 'deepseek':
        return Icons.memory;
      case 'anthropic':
        return Icons.android;
      case 'google':
        return Icons.search;
      case 'alibaba':
        return Icons.cloud;
      case 'baidu':
        return Icons.translate;
      default:
        return Icons.smart_toy;
    }
  }

  /// 获取服务商颜色
  static Color getProviderColor(AIProviderModel provider) {
    switch (provider.name.toLowerCase()) {
      case 'openai':
        return const Color(0xFF10A37F);
      case 'deepseek':
        return const Color(0xFF3B82F6);
      case 'anthropic':
        return const Color(0xFFDB4444);
      case 'google':
        return const Color(0xFF4285F4);
      case 'alibaba':
        return const Color(0xFFFF6A00);
      case 'baidu':
        return const Color(0xFF2932E1);
      default:
        return AppConstants.primaryColor;
    }
  }

  /// 获取状态文本
  static String getStatusText(bool enabled, bool isHealthy) {
    if (!enabled) {
      return '已禁用';
    } else if (isHealthy) {
      return '连接正常';
    } else {
      return '连接异常';
    }
  }

  /// 获取状态颜色
  static Color getStatusColor(bool enabled, bool isHealthy) {
    if (!enabled) {
      return AppConstants.textTertiaryColor;
    } else if (isHealthy) {
      return AppConstants.successColor;
    } else {
      return AppConstants.errorColor;
    }
  }

  /// 遮罩URL
  static String maskUrl(String url) {
    if (url.length <= 30) {
      return url;
    }
    return '${url.substring(0, 15)}...${url.substring(url.length - 10)}';
  }

  /// 遮罩API密钥
  static String maskApiKey(String apiKey) {
    if (apiKey.length <= 8) {
      return '*' * apiKey.length;
    }
    return '${apiKey.substring(0, 4)}${'*' * (apiKey.length - 8)}${apiKey.substring(apiKey.length - 4)}';
  }

  /// 格式化日期时间
  static String formatDateTime(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
  }
}
