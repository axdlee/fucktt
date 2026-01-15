// ignore_for_file: prefer_relative_imports
import 'package:get_it/get_it.dart';
import 'package:value_filter/abstract/i_cache_manager.dart';
import 'package:value_filter/abstract/i_image_processor.dart';
import 'package:value_filter/constants/environment_config.dart';
import 'package:value_filter/services/cache/cache_manager.dart';
import 'package:value_filter/services/image_processing/image_processor.dart';

/// 服务定位器
///
/// 使用GetIt管理所有服务的依赖注入
final serviceLocator = GetIt.instance;

/// 初始化服务定位器
///
/// 注册所有服务和单例
Future<void> setupServiceLocator({Environment env = Environment.dev}) async {
  await serviceLocator.reset();

  final environmentConfig = EnvironmentConfig(env);
  serviceLocator.registerSingleton<EnvironmentConfig>(environmentConfig);

  registerServices();
}

/// 注册所有服务实现
void registerServices() {
  registerCoreServices();
  registerInfrastructureServices();
  registerBusinessServices();
}

/// 注册核心服务
void registerCoreServices() {}

/// 注册基础设施服务
void registerInfrastructureServices() {
  // 注册CacheManager（需要先注册，因为ImageProcessor依赖它）
  serviceLocator.registerLazySingleton<ICacheManager>(
    () => CacheManager(),
  );

  // 注册ImageProcessor（注入CacheManager依赖）
  serviceLocator.registerLazySingleton<IImageProcessor>(
    () => ImageProcessor(serviceLocator<ICacheManager>()),
  );
}

/// 注册业务服务
void registerBusinessServices() {}
