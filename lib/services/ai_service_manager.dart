// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:async';
import 'dart:developer';
import '../models/ai_provider_model.dart';
import 'ai_service_interface.dart';
import 'ai_service_cache_helper.dart';
import 'ai_service_health_manager.dart';
import 'ai_service_provider_helper.dart';

/// AI服务管理器 - 统一管理所有AI服务提供商
class AIServiceManager {
  static final AIServiceManager _instance = AIServiceManager._internal();
  factory AIServiceManager() => _instance;
  AIServiceManager._internal();

  final Map<String, AIService> _services = {};

  final AIServiceCacheHelper _cacheHelper = AIServiceCacheHelper();
  late final AIServiceHealthManager _healthManager;
  late final AIServiceProviderHelper _providerHelper;

  /// 测试环境标志
  bool _isTestEnvironment = false;

  /// 是否已初始化
  bool _isInitialized = false;

  /// 是否在测试环境中
  bool get isTestEnvironment => _isTestEnvironment;

  /// 设置测试环境
  void setTestEnvironment(bool isTest) {
    _isTestEnvironment = isTest;
  }

  /// 初始化AI服务管理器
  Future<void> initialize() async {
    if (_isInitialized) return;

    _providerHelper = AIServiceProviderHelper();
    _healthManager = AIServiceHealthManager(_services);

    await _loadAIProviders();
    await _healthManager.performHealthChecks();

    _isInitialized = true;
  }

  /// 加载AI服务提供商
  Future<void> _loadAIProviders() async {
    final providers = await _providerHelper.loadEnabledProviders();

    _services.clear();

    for (final provider in providers) {
      try {
        final service = _providerHelper.createService(provider);
        _services[provider.id] = service;
      } catch (e) {
        log('创建AI服务失败 ${provider.id}: $e', name: 'AIServiceManager');
      }
    }
  }

  /// 获取AI服务
  AIService? getService(String providerId) {
    return _services[providerId];
  }

  /// 获取可用的AI服务列表
  List<AIService> getAvailableServices() {
    return _healthManager.getHealthyServices();
  }

  /// 获取最佳可用服务（按优先级）
  AIService? getBestAvailableService() {
    final availableServices = getAvailableServices();
    if (availableServices.isEmpty) return null;

    // 按优先级排序
    availableServices
        .sort((a, b) => a.provider.priority.compareTo(b.provider.priority));
    return availableServices.first;
  }

  /// 根据功能选择最佳服务
  AIService? selectServiceForTask(String task) {
    final availableServices = getAvailableServices();
    if (availableServices.isEmpty) return null;

    // 可以根据不同任务类型选择最适合的AI服务
    // 目前简单按优先级选择
    return getBestAvailableService();
  }

  /// 执行AI请求（带负载均衡和重试）
  Future<AIResponse> executeRequest({
    required String prompt,
    String? providerId,
    String? modelId,
    Map<String, dynamic>? parameters,
    int maxRetries = 2,
  }) async {
    // 生成缓存键
    final cacheKey =
        _cacheHelper.generateCacheKey(prompt, providerId, modelId, parameters);

    // 检查缓存
    final cached = _cacheHelper.getCachedResponse(cacheKey);
    if (cached != null) {
      return cached;
    }

    AIService? service;

    if (providerId != null) {
      service = getService(providerId);
    } else {
      service = getBestAvailableService();
    }

    if (service == null) {
      throw AIServiceException('没有可用的AI服务');
    }

    // 执行请求，带重试机制
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final response = await service!.chat(
          prompt: prompt,
          modelId: modelId,
          parameters: parameters,
        );

        if (response.success == true) {
          // 缓存成功的响应
          await _cacheHelper.cacheResponse(cacheKey, response);
          return response;
        } else {
          throw AIServiceException(response.errorMessage ?? '请求失败');
        }
      } catch (e) {
        // 标记服务为不健康
        if (service != null) {
          _healthManager.markServiceHealth(service.provider.id, false);
        }

        if (attempt == maxRetries) {
          rethrow;
        }

        // 尝试使用下一个可用服务
        final availableServices = getAvailableServices();
        if (availableServices.isNotEmpty) {
          service = availableServices.first;
        } else {
          rethrow;
        }
      }
    }

    throw AIServiceException('所有重试都失败了');
  }

  /// 执行流式AI请求
  Stream<String> executeStreamRequest({
    required String prompt,
    String? providerId,
    String? modelId,
    Map<String, dynamic>? parameters,
  }) async* {
    AIService? service;

    if (providerId != null) {
      service = getService(providerId);
    } else {
      service = getBestAvailableService();
    }

    if (service == null) {
      throw AIServiceException('没有可用的AI服务');
    }

    try {
      yield* service.chatStream(
        prompt: prompt,
        modelId: modelId,
        parameters: parameters,
      );
    } catch (e) {
      // 标记服务为不健康
      _healthManager.markServiceHealth(service.provider.id, false);
      rethrow;
    }
  }

  /// 定期健康检查
  void startPeriodicHealthCheck(
      {Duration interval = const Duration(minutes: 5)}) {
    _healthManager.startPeriodicHealthCheck(interval: interval);
  }

  /// 停止定期健康检查
  void stopPeriodicHealthCheck() {
    _healthManager.stopPeriodicHealthCheck();
  }

  /// 添加新的AI服务提供商
  Future<void> addProvider(AIProviderModel provider) async {
    await _providerHelper.addProvider(provider);

    if (provider.enabled) {
      try {
        final service = _providerHelper.createService(provider);
        _services[provider.id] = service;

        // 立即进行健康检查
        final isHealthy = await service.checkAvailability();
        _healthManager.markServiceHealth(provider.id, isHealthy);
      } catch (e) {
        log('添加AI服务失败 ${provider.id}: $e', name: 'AIServiceManager');
      }
    }
  }

  /// 更新AI服务提供商
  Future<void> updateProvider(AIProviderModel provider) async {
    await _providerHelper.updateProvider(provider);

    // 移除旧服务
    final oldService = _services[provider.id];
    if (oldService != null) {
      _providerHelper.disposeService(oldService);
    }
    _services.remove(provider.id);

    // 添加新服务
    if (provider.enabled) {
      try {
        final service = _providerHelper.createService(provider);
        _services[provider.id] = service;

        final isHealthy = await service.checkAvailability();
        _healthManager.markServiceHealth(provider.id, isHealthy);
      } catch (e) {
        log('更新AI服务失败 ${provider.id}: $e', name: 'AIServiceManager');
      }
    }
  }

  /// 删除AI服务提供商
  Future<void> removeProvider(String providerId) async {
    await _providerHelper.removeProvider(providerId);

    final service = _services[providerId];
    if (service != null) {
      _providerHelper.disposeService(service);
    }

    _services.remove(providerId);
  }

  /// 测试AI服务提供商配置
  Future<bool> testProvider(AIProviderModel provider) async {
    return await _providerHelper.testProvider(provider);
  }

  /// 获取服务健康状态
  Map<String, bool> getHealthStatus() {
    return _healthManager.healthStatus;
  }

  /// 获取服务统计信息
  Map<String, dynamic> getServiceStatistics() {
    return _healthManager.getStatistics();
  }

  /// 重新加载所有服务
  Future<void> reloadServices() async {
    // 清理现有服务
    for (final service in _services.values) {
      _providerHelper.disposeService(service);
    }

    _services.clear();

    // 重新加载
    await _loadAIProviders();
    await _healthManager.performHealthChecks();
  }

  /// 释放资源
  void dispose() {
    if (_isInitialized) {
      stopPeriodicHealthCheck();
      _healthManager.dispose();
    }
    for (final service in _services.values) {
      _providerHelper.disposeService(service);
    }

    _services.clear();
    _isInitialized = false;
  }
}
