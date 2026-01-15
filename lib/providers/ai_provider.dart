// ignore_for_file: curly_braces_in_flow_control_structures
import '../base/provider_base.dart';
import '../models/ai_provider_model.dart';
import '../models/ai_state.dart';
import '../services/ai_service_manager.dart';
import '../services/ai_service_interface.dart';
import '../services/storage_service.dart';

class AIProvider extends ProviderBase<AIState> {
  final _serviceManager = AIServiceManager();

  AIProvider() : super('ai_provider') {
    updateData(const AIState());
  }

  @override
  Future<void> fetchDataInternal() async => await initialize();

  List<AIProviderModel> get providers => data?.providers ?? [];
  Map<String, bool> get healthStatus => data?.healthStatus ?? {};
  bool get isInitialized => data?.isInitialized ?? false;
  bool get hasAvailableServices => data?.hasAvailableServices ?? false;
  List<AIProviderModel> get enabledProviders => data?.enabledProviders ?? [];
  List<AIProviderModel> get healthyProviders => data?.healthyProviders ?? [];
  AIProviderModel? getProvider(String providerId) =>
      data?.getProvider(providerId);
  bool get hasActiveRequest => data?.hasActiveRequest ?? false;
  String? get currentRequestId => data?.currentRequestId;

  /// 设置测试环境标志
  void setTestEnvironment(bool isTest) {
    _serviceManager.setTestEnvironment(isTest);
  }

  Future<void> initialize() async {
    if (isInitialized) return;
    await _withUpdate(() async {
      await _serviceManager.initialize();
      await _loadProviders();
      await _updateHealthStatus();

      // 仅在非测试环境中启动定期健康检查
      if (!_serviceManager.isTestEnvironment) {
        _serviceManager.startPeriodicHealthCheck();
      }

      updateData(data!.copyWith(isInitialized: true));
      clearError();
    }, 'AI服务初始化失败');
  }

  Future<void> _loadProviders() async {
    final box = await StorageService.aiProviderBox;
    final providersList = box.values.toList().cast<AIProviderModel>()
      ..sort((a, b) => a.priority.compareTo(b.priority));
    updateData(data!.copyWith(providers: providersList));
  }

  Future<void> _updateHealthStatus() async => updateData(
      data!.copyWith(healthStatus: _serviceManager.getHealthStatus()));

  Future<void> addProvider(AIProviderModel provider) async =>
      await _withUpdate(() async {
        await _serviceManager.addProvider(provider);
        await _loadProviders();
        await _updateHealthStatus();
      }, '添加AI服务失败');

  Future<void> updateProvider(AIProviderModel provider) async =>
      await _withUpdate(() async {
        await _serviceManager.updateProvider(provider);
        await _loadProviders();
        await _updateHealthStatus();
      }, '更新AI服务失败');

  Future<void> removeProvider(String providerId) async =>
      await _withUpdate(() async {
        await _serviceManager.removeProvider(providerId);
        await _loadProviders();
        await _updateHealthStatus();
      }, '删除AI服务失败');

  Future<bool> testProvider(AIProviderModel provider) async {
    final result = await _withTest(
        () => _serviceManager.testProvider(provider), '测试AI服务失败');
    return result ?? false;
  }

  Future<AIResponse?> executeRequest({
    required String prompt,
    String? providerId,
    String? modelId,
    Map<String, dynamic>? parameters,
  }) async {
    final requestId = DateTime.now().microsecondsSinceEpoch.toString();
    updateData(data!.copyWith(currentRequestId: requestId));

    try {
      notifyListeners();
      final response = await _serviceManager.executeRequest(
        prompt: prompt,
        providerId: providerId,
        modelId: modelId,
        parameters: parameters,
      );
      await _updateHealthStatus();
      clearError();
      if (data?.currentRequestId == requestId) {
        updateData(data!.copyWith(currentRequestId: null));
        notifyListeners();
      }
      return response;
    } catch (e) {
      setError('AI请求失败: $e');
      await _updateHealthStatus();
      if (data?.currentRequestId == requestId) {
        updateData(data!.copyWith(currentRequestId: null));
        notifyListeners();
      }
      return null;
    }
  }

  Stream<String>? executeStreamRequest({
    required String prompt,
    String? providerId,
    String? modelId,
    Map<String, dynamic>? parameters,
  }) {
    try {
      clearError();
      return _serviceManager.executeStreamRequest(
        prompt: prompt,
        providerId: providerId,
        modelId: modelId,
        parameters: parameters,
      );
    } catch (e) {
      setError('流式AI请求失败: $e');
      return null;
    }
  }

  Map<String, dynamic> getServiceStatistics() =>
      _serviceManager.getServiceStatistics();

  Future<void> refreshServices() async => await _withUpdate(() async {
        await _serviceManager.reloadServices();
        await _loadProviders();
        await _updateHealthStatus();
        notifyListeners();
      }, '刷新服务状态失败');

  AIService? getServiceForProvider(String providerId) =>
      _serviceManager.getService(providerId);

  Future<List<ModelConfig>> getAvailableModels(String providerId) async {
    try {
      final service = _serviceManager.getService(providerId);
      if (service != null) return await service.getAvailableModels();
      return [];
    } catch (e) {
      setError('获取模型列表失败: $e');
      return [];
    }
  }

  Future<void> setProviderPriority(String providerId, int priority) async {
    final provider = getProvider(providerId);
    if (provider != null)
      await updateProvider(provider.copyWith(
        priority: priority,
        updatedAt: DateTime.now(),
      ));
  }

  Future<void> toggleProvider(String providerId) async {
    final provider = getProvider(providerId);
    if (provider != null)
      await updateProvider(provider.copyWith(
        enabled: !provider.enabled,
        updatedAt: DateTime.now(),
      ));
  }

  AIProviderModel createOpenAIProvider({
    required String apiKey,
    String baseUrl = 'https://api.openai.com/v1',
  }) =>
      AIProviderModel(
        id: 'openai_${DateTime.now().microsecondsSinceEpoch}',
        name: 'openai',
        displayName: 'OpenAI',
        baseUrl: baseUrl,
        apiKey: apiKey,
        supportedModels: [
          ModelConfig(modelId: 'gpt-3.5-turbo', displayName: 'GPT-3.5 Turbo'),
          ModelConfig(modelId: 'gpt-4', displayName: 'GPT-4'),
          ModelConfig(modelId: 'gpt-4-turbo', displayName: 'GPT-4 Turbo'),
        ],
        enabled: true,
        description: 'OpenAI官方API服务',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        priority: 1,
      );

  AIProviderModel createDeepSeekProvider({
    required String apiKey,
    String baseUrl = 'https://api.deepseek.com/v1',
  }) =>
      AIProviderModel(
        id: 'deepseek_${DateTime.now().microsecondsSinceEpoch}',
        name: 'deepseek',
        displayName: 'DeepSeek',
        baseUrl: baseUrl,
        apiKey: apiKey,
        supportedModels: [
          ModelConfig(modelId: 'deepseek-chat', displayName: 'DeepSeek Chat'),
          ModelConfig(modelId: 'deepseek-coder', displayName: 'DeepSeek Coder'),
        ],
        enabled: true,
        description: 'DeepSeek AI服务',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        priority: 2,
      );

  AIProviderModel createCustomProvider({
    required String name,
    required String displayName,
    required String apiKey,
    required String baseUrl,
    String? description,
    List<ModelConfig>? supportedModels,
    int priority = 5,
  }) =>
      AIProviderModel(
        id: '${name.toLowerCase()}_${DateTime.now().microsecondsSinceEpoch}',
        name: name.toLowerCase(),
        displayName: displayName,
        baseUrl: baseUrl,
        apiKey: apiKey,
        supportedModels: supportedModels ??
            [ModelConfig(modelId: 'default', displayName: '默认模型')],
        enabled: true,
        description: description ?? '自定义AI服务',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        priority: priority,
      );

  Future<void> _withUpdate(
      Future<void> Function() updateFn, String errorMsg) async {
    setLoading(true);
    try {
      await updateFn();
      clearError();
      notifyListeners();
    } catch (e) {
      setError(errorMsg);
    } finally {
      setLoading(false);
    }
  }

  Future<T?> _withTest<T>(Future<T?> Function() testFn, String errorMsg) async {
    setLoading(true);
    try {
      final result = await testFn();
      clearError();
      return result;
    } catch (e) {
      setError(errorMsg);
      return null;
    } finally {
      setLoading(false);
    }
  }

  @override
  void dispose() {
    _serviceManager.dispose();
    super.dispose();
  }
}
