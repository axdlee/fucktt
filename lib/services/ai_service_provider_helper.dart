// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';
import '../models/ai_provider_model.dart';
import 'ai_service_interface.dart';
import 'openai_compatible_service.dart';
import 'ai_simulation_service.dart';
import 'storage_service.dart';

/// AI服务提供商辅助类
class AIServiceProviderHelper {
  /// 创建AI服务实例
  AIService createService(AIProviderModel provider) {
    // 根据provider的类型创建对应的服务
    switch (provider.name.toLowerCase()) {
      case 'simulation':
        return AISimulationService();
      default:
        // 默认使用OpenAI兼容的服务
        return OpenAICompatibleService(provider);
    }
  }

  /// 加载启用的提供商
  Future<List<AIProviderModel>> loadEnabledProviders() async {
    try {
      final box = await StorageService.aiProviderBox;
      return box.values
          .cast<AIProviderModel>()
          .where((provider) => provider.enabled)
          .toList();
    } catch (e) {
      log('加载AI提供商失败: $e', name: 'AIServiceProviderHelper');
      return [];
    }
  }

  /// 添加提供商
  Future<void> addProvider(AIProviderModel provider) async {
    try {
      final box = await StorageService.aiProviderBox;
      await box.put(provider.id, provider);
    } catch (e) {
      log('添加AI提供商失败 ${provider.id}: $e', name: 'AIServiceProviderHelper');
      rethrow;
    }
  }

  /// 更新提供商
  Future<void> updateProvider(AIProviderModel provider) async {
    try {
      final box = await StorageService.aiProviderBox;
      await box.put(provider.id, provider);
    } catch (e) {
      log('更新AI提供商失败 ${provider.id}: $e', name: 'AIServiceProviderHelper');
      rethrow;
    }
  }

  /// 删除提供商
  Future<void> removeProvider(String providerId) async {
    try {
      final box = await StorageService.aiProviderBox;
      await box.delete(providerId);
    } catch (e) {
      log('删除AI提供商失败 $providerId: $e', name: 'AIServiceProviderHelper');
      rethrow;
    }
  }

  /// 测试提供商配置
  Future<bool> testProvider(AIProviderModel provider) async {
    try {
      final service = createService(provider);
      return await service.validateConfiguration();
    } catch (e) {
      log('测试AI服务配置失败: $e', name: 'AIServiceProviderHelper');
      return false;
    }
  }

  /// 释放服务资源
  void disposeService(AIService service) {
    if (service is OpenAICompatibleService) {
      service.dispose();
    }
  }
}
