// ignore_for_file: prefer_final_fields, prefer_final_locals
// ignore_for_file: prefer_relative_imports
import 'package:value_filter/abstract/i_error_reporter.dart';
import 'package:sentry_flutter/sentry_flutter.dart' as sentry;

/// 错误上报器
///
/// 提供Sentry错误上报功能
class ErrorReporter implements IErrorReporter {
  final _breadcrumbs = <Breadcrumb>[];
  final _contexts = <String, Map<String, dynamic>>{};
  final _tags = <String, String>{};

  String _sentryDSN = '';
  String _environment = 'development';
  bool _enabled = true;
  double _sampleRate = 1.0;

  @override
  String get sentryDSN => _sentryDSN;

  @override
  String get environment => _environment;

  @override
  Map<String, String> get tags => _tags;

  @override
  bool get enabled => _enabled;

  @override
  double get sampleRate => _sampleRate;

  ErrorReporter({
    String? dsn,
    String? environment,
    bool enabled = true,
    double sampleRate = 1.0,
  })  : _enabled = enabled,
        _sampleRate = sampleRate,
        _sentryDSN = dsn ?? '',
        _environment = environment ?? 'development';

  @override
  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  @override
  void setSampleRate(double rate) {
    if (rate < 0.0 || rate > 1.0) {
      throw ArgumentError(
          'ERROR_REPORTER_SAMPLE_RATE: Sample rate must be between 0.0 and 1.0');
    }
    _sampleRate = rate;
  }

  @override
  void reportError(Object error, StackTrace? stackTrace,
      {Map<String, dynamic>? context}) {
    sentry.Sentry.captureException(
      error,
      stackTrace: stackTrace,
    );
  }

  @override
  void reportMessage(String message,
      {SentryLevel level = SentryLevel.info, Map<String, dynamic>? context}) {
    if (message.isEmpty) {
      throw ArgumentError(
          'ERROR_REPORTER_INVALID_INPUT: Message cannot be null');
    }

    sentry.Sentry.captureMessage(
      message,
      level: _mapLevel(level),
    );
  }

  @override
  void captureException(dynamic exception,
      {StackTrace? stackTrace, Map<String, dynamic>? context}) {
    if (exception == null) {
      throw ArgumentError(
          'ERROR_REPORTER_INVALID_INPUT: Exception cannot be null');
    }

    sentry.Sentry.captureException(
      exception,
      stackTrace: stackTrace,
    );
  }

  @override
  void setUser(UserContext user) {
    sentry.Sentry.configureScope((scope) {
      scope.setUser(sentry.SentryUser(
        id: user.id,
        username: user.username,
        email: user.email,
      ));
      if (user.extra != null) {
        for (final entry in user.extra!.entries) {
          scope.setTag(entry.key, entry.value.toString());
        }
      }
    });
  }

  @override
  void clearUser() {
    sentry.Sentry.configureScope((scope) => scope.setUser(null));
  }

  @override
  void addBreadcrumb(Breadcrumb breadcrumb) {
    _breadcrumbs.add(breadcrumb);

    sentry.Sentry.addBreadcrumb(
      sentry.Breadcrumb(
        category: breadcrumb.category.name,
        message: breadcrumb.message,
        level: _mapBreadcrumbLevel(breadcrumb.level),
        data: breadcrumb.data,
      ),
    );
  }

  @override
  void clearBreadcrumbs() {
    _breadcrumbs.clear();
    sentry.Sentry.configureScope((scope) => scope.clearBreadcrumbs());
  }

  @override
  void setContext(String key, Map<String, dynamic> value) {
    if (key.isEmpty) {
      throw ArgumentError('ERROR_REPORTER_INVALID_INPUT: Key cannot be empty');
    }

    _contexts[key] = value;
  }

  @override
  void clearContext(String key) {
    if (key.isEmpty) {
      throw ArgumentError('ERROR_REPORTER_INVALID_INPUT: Key cannot be null');
    }

    _contexts.remove(key);
  }

  @override
  void clearContexts() {
    _contexts.clear();
  }

  sentry.SentryLevel _mapLevel(SentryLevel level) {
    switch (level) {
      case SentryLevel.debug:
        return sentry.SentryLevel.debug;
      case SentryLevel.info:
        return sentry.SentryLevel.info;
      case SentryLevel.warning:
        return sentry.SentryLevel.warning;
      case SentryLevel.error:
        return sentry.SentryLevel.error;
      case SentryLevel.fatal:
        return sentry.SentryLevel.fatal;
    }
  }

  sentry.SentryLevel _mapBreadcrumbLevel(BreadcrumbLevel level) {
    switch (level) {
      case BreadcrumbLevel.debug:
        return sentry.SentryLevel.debug;
      case BreadcrumbLevel.info:
        return sentry.SentryLevel.info;
      case BreadcrumbLevel.warning:
        return sentry.SentryLevel.warning;
      case BreadcrumbLevel.error:
        return sentry.SentryLevel.error;
    }
  }
}
