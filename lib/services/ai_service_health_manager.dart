// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:async';
import 'dart:developer';
import 'ai_service_interface.dart';

/// AI服务健康检查管理器
class AIServiceHealthManager {
  final Map<String, DateTime> _lastHealthCheck = {};
  final Map<String, bool> _healthStatus = {};
  final Map<String, AIService> _services;
  Timer? _healthCheckTimer;

  AIServiceHealthManager(this._services);

  /// 获取服务健康状态
  Map<String, bool> get healthStatus => Map.from(_healthStatus);

  /// 获取最后健康检查时间
  Map<String, DateTime> get lastHealthCheck => Map.from(_lastHealthCheck);

  /// 执行健康检查
  Future<void> performHealthChecks() async {
    final futures = _services.entries.map((entry) async {
      final providerId = entry.key;
      final service = entry.value;

      try {
        final isHealthy = await service.checkAvailability();
        _healthStatus[providerId] = isHealthy;
        _lastHealthCheck[providerId] = DateTime.now();
      } catch (e) {
        _healthStatus[providerId] = false;
        _lastHealthCheck[providerId] = DateTime.now();
        log('健康检查失败 $providerId: $e', name: 'AIServiceHealthManager');
      }
    });

    await Future.wait(futures);
  }

  /// 定期健康检查
  void startPeriodicHealthCheck(
      {Duration interval = const Duration(minutes: 5)}) {
    _healthCheckTimer?.cancel(); // 取消之前的Timer
    _healthCheckTimer = Timer.periodic(interval, (timer) {
      performHealthChecks();
    });
  }

  /// 停止定期健康检查
  void stopPeriodicHealthCheck() {
    _healthCheckTimer?.cancel();
    _healthCheckTimer = null;
  }

  /// 释放资源
  void dispose() {
    stopPeriodicHealthCheck();
    _healthStatus.clear();
    _lastHealthCheck.clear();
  }

  /// 标记服务健康状态
  void markServiceHealth(String providerId, bool isHealthy) {
    _healthStatus[providerId] = isHealthy;
    _lastHealthCheck[providerId] = DateTime.now();
  }

  /// 获取健康服务列表
  List<AIService> getHealthyServices() {
    return _services.values
        .where((service) => _healthStatus[service.provider.id] == true)
        .toList();
  }

  /// 获取服务统计信息
  Map<String, dynamic> getStatistics() {
    final stats = <String, dynamic>{};

    stats['totalServices'] = _services.length;
    stats['healthyServices'] =
        _healthStatus.values.where((healthy) => healthy).length;
    stats['unhealthyServices'] =
        _healthStatus.values.where((healthy) => !healthy).length;

    final serviceDetails = <String, Map<String, dynamic>>{};
    for (final entry in _services.entries) {
      final providerId = entry.key;
      final service = entry.value;

      serviceDetails[providerId] = {
        'name': service.provider.displayName,
        'healthy': _healthStatus[providerId] ?? false,
        'lastCheck': _lastHealthCheck[providerId]?.toIso8601String(),
        'priority': service.provider.priority,
        'enabled': service.provider.enabled,
      };
    }

    stats['services'] = serviceDetails;
    return stats;
  }
}
