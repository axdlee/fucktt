// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../models/ai_provider_model.dart';

/// AI服务状态模型
///
/// 封装AIProvider的所有状态数据
class AIState {
  final List<AIProviderModel> providers;
  final Map<String, bool> healthStatus;
  final bool isInitialized;
  final String? currentRequestId;

  const AIState({
    this.providers = const [],
    this.healthStatus = const {},
    this.isInitialized = false,
    this.currentRequestId,
  });

  /// 获取所有提供商
  List<AIProviderModel> get allProviders => providers;

  /// 获取启用的服务提供商
  List<AIProviderModel> get enabledProviders =>
      providers.where((provider) => provider.enabled).toList();

  /// 获取健康的服务提供商
  List<AIProviderModel> get healthyProviders => providers
      .where((provider) =>
          provider.enabled && (healthStatus[provider.id] ?? false))
      .toList();

  /// 是否有可用服务
  bool get hasAvailableServices =>
      healthStatus.values.any((healthy) => healthy);

  /// 是否有正在进行的请求
  bool get hasActiveRequest => currentRequestId != null;

  /// 获取提供商
  AIProviderModel? getProvider(String providerId) {
    try {
      return providers.firstWhere((provider) => provider.id == providerId);
    } catch (e) {
      return null;
    }
  }

  /// 复制并更新部分状态
  AIState copyWith({
    List<AIProviderModel>? providers,
    Map<String, bool>? healthStatus,
    bool? isInitialized,
    String? currentRequestId,
  }) {
    return AIState(
      providers: providers ?? this.providers,
      healthStatus: healthStatus ?? this.healthStatus,
      isInitialized: isInitialized ?? this.isInitialized,
      currentRequestId: currentRequestId ?? this.currentRequestId,
    );
  }

  @override
  String toString() {
    return 'AIState('
        'providers: ${providers.length}, '
        'healthStatus: ${healthStatus.length}, '
        'isInitialized: $isInitialized, '
        'hasActiveRequest: $hasActiveRequest)';
  }
}
