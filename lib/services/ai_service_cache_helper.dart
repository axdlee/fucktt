// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:convert';
import 'dart:developer';
import 'package:crypto/crypto.dart';
import '../abstract/i_cache_manager.dart';
import 'ai_service_interface.dart';
import '../utils/di/service_locator.dart';

/// AI服务缓存辅助类
class AIServiceCacheHelper {
  /// 缓存TTL：10分钟（AI结果相对稳定）
  static const cacheTTL = Duration(minutes: 10);

  /// 获取缓存管理器
  ICacheManager? get cacheManager {
    try {
      return serviceLocator<ICacheManager>();
    } catch (e) {
      log('CacheManager未注册', name: 'AIServiceCacheHelper');
      return null;
    }
  }

  /// 生成缓存键
  String generateCacheKey(
    String prompt,
    String? providerId,
    String? modelId,
    Map<String, dynamic>? parameters,
  ) {
    final requestData = {
      'prompt': prompt,
      'providerId': providerId ?? 'auto',
      'modelId': modelId ?? 'default',
      'parameters': parameters ?? {},
    };
    final jsonString = jsonEncode(requestData);
    final hash = sha256.convert(jsonString.codeUnits).toString();
    return 'ai_req_${hash.substring(0, 16)}';
  }

  /// 获取缓存响应
  AIResponse? getCachedResponse(String cacheKey) {
    final cached = cacheManager?.get<AIResponse>(cacheKey);
    if (cached != null) {
      log('AI请求命中缓存: ${cacheKey.substring(0, 16)}...',
          name: 'AIServiceCacheHelper');
    }
    return cached;
  }

  /// 缓存响应
  Future<void> cacheResponse(String cacheKey, AIResponse response) async {
    try {
      await cacheManager?.put(cacheKey, response, ttl: cacheTTL);
      log('AI响应已缓存: ${cacheKey.substring(0, 16)}...',
          name: 'AIServiceCacheHelper');
    } catch (e) {
      log('缓存AI响应失败: $e', name: 'AIServiceCacheHelper');
    }
  }
}
