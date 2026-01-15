// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'cicd/cicd_models.dart';

/// CI/CD流水线接口
abstract class ICICDPipeline {
  /// 获取流水线状态
  PipelineStatus get status;

  /// 获取最大重试次数
  int get maxRetries;

  /// 获取超时时间
  Duration get timeout;

  /// 获取Webhook URL
  String? get webhookUrl;

  /// 添加阶段
  ///
  /// 参数 [stage] 阶段, 不能为null
  /// 抛出 [ArgumentError] 如果stage为null或名称重复
  void addStage(Stage stage);

  /// 移除阶段
  ///
  /// 参数 [stageName] 阶段名称, 不能为空
  /// 抛出 [ArgumentError] 如果stageName为空或阶段不存在
  /// 抛出 [StateError] 如果流水线正在运行
  void removeStage(String stageName);

  /// 获取阶段
  ///
  /// 参数 [stageName] 阶段名称
  /// 返回 [Stage?] 阶段, 不存在返回null
  /// 抛出 [ArgumentError] 如果stageName为空
  Stage? getStage(String stageName);

  /// 执行流水线
  ///
  /// 返回 [Future<PipelineResult>] 执行结果
  /// 抛出 [StateError] 如果流水线已在运行
  /// 抛出 [PipelineException] 如果执行失败
  Future<PipelineResult> execute();

  /// 获取流水线状态
  ///
  /// 返回 [PipelineStatus] 当前状态
  PipelineStatus getStatus();

  /// 取消流水线
  ///
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [StateError] 如果流水线未运行
  Future<void> cancel();

  /// 获取流水线报告
  ///
  /// 返回 [PipelineReport] 流水线报告
  /// 抛出 [StateError] 如果流水线未完成
  PipelineReport getReport();

  /// 重试失败的阶段
  ///
  /// 参数 [stageNames] 阶段名称列表, 可选, 默认重试所有失败阶段
  /// 返回 [Future<PipelineResult>] 重试结果
  /// 抛出 [StateError] 如果流水线未完成
  Future<PipelineResult> retry({List<String>? stageNames});

  /// 获取执行日志
  ///
  /// 返回 [List<PipelineLogEntry>] 执行日志
  List<PipelineLogEntry> getExecutionLogs();
}
