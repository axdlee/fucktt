// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// 流水线状态
enum PipelineStatus {
  pending,
  running,
  succeeded,
  failed,
  cancelled,
  timeout,
}

/// 阶段状态
enum StageStatus {
  pending,
  running,
  succeeded,
  failed,
  skipped,
}

/// 任务状态
enum JobStatus {
  pending,
  running,
  succeeded,
  failed,
}

/// 阶段执行策略
enum StageExecutionStrategy {
  sequential,
  parallel,
  matrix,
}

/// 产出物类型
enum ArtifactType {
  report,
  binary,
  log,
  coverage,
  documentation,
}

/// 阶段
class Stage {
  final String name;
  final List<Job> jobs;
  final StageExecutionStrategy strategy;
  final Duration? timeout;
  final List<String> dependsOn;
  final bool continueOnError;

  const Stage({
    required this.name,
    required this.jobs,
    required this.strategy,
    this.timeout,
    this.dependsOn = const [],
    this.continueOnError = false,
  });
}

/// 任务
class Job {
  final String name;
  final String command;
  final Map<String, String> env;
  final List<Artifact> artifacts;
  final int? timeout;
  final int retries;

  const Job({
    required this.name,
    required this.command,
    this.env = const {},
    this.artifacts = const [],
    this.timeout,
    this.retries = 0,
  });
}

/// 产出物
class Artifact {
  final String name;
  final String path;
  final ArtifactType type;

  const Artifact({
    required this.name,
    required this.path,
    required this.type,
  });
}

/// 流水线结果
class PipelineResult {
  final PipelineStatus status;
  final List<StageResult> stageResults;
  final Duration duration;
  final String? errorMessage;
  final List<Artifact> artifacts;

  const PipelineResult({
    required this.status,
    required this.stageResults,
    required this.duration,
    this.errorMessage,
    required this.artifacts,
  });
}

/// 阶段结果
class StageResult {
  final String stageName;
  final StageStatus status;
  final List<JobResult> jobResults;
  final Duration duration;
  final String? errorMessage;

  const StageResult({
    required this.stageName,
    required this.status,
    required this.jobResults,
    required this.duration,
    this.errorMessage,
  });
}

/// 任务结果
class JobResult {
  final String jobName;
  final JobStatus status;
  final Duration duration;
  final String? output;
  final String? errorMessage;

  const JobResult({
    required this.jobName,
    required this.status,
    required this.duration,
    this.output,
    this.errorMessage,
  });
}

/// 流水线报告
class PipelineReport {
  final String pipelineId;
  final PipelineStatus status;
  final DateTimeRange executionTime;
  final List<StageReport> stageReports;
  final Map<String, dynamic> metadata;
  final String summary;

  const PipelineReport({
    required this.pipelineId,
    required this.status,
    required this.executionTime,
    required this.stageReports,
    required this.metadata,
    required this.summary,
  });
}

/// 阶段报告
class StageReport {
  final String stageName;
  final StageStatus status;
  final Duration duration;
  final List<JobReport> jobReports;
  final String? notes;

  const StageReport({
    required this.stageName,
    required this.status,
    required this.duration,
    required this.jobReports,
    this.notes,
  });
}

/// 任务报告
class JobReport {
  final String jobName;
  final JobStatus status;
  final Duration duration;
  final List<Artifact> artifacts;
  final String? logs;
  final String? errorMessage;

  const JobReport({
    required this.jobName,
    required this.status,
    required this.duration,
    required this.artifacts,
    this.logs,
    this.errorMessage,
  });
}

/// 流水线日志条目
class PipelineLogEntry {
  final DateTime timestamp;
  final String level;
  final String message;
  final String? stageName;
  final String? jobName;
  final Map<String, dynamic>? context;

  const PipelineLogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.stageName,
    this.jobName,
    this.context,
  });
}

/// 时间范围
class DateTimeRange {
  final DateTime start;
  final DateTime end;

  const DateTimeRange({required this.start, required this.end});
}

/// 流水线异常
class PipelineException implements Exception {
  final String message;
  final dynamic innerException;

  PipelineException(this.message, [this.innerException]);

  @override
  String toString() => 'PipelineException: $message';
}
