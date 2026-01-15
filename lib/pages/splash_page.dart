// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../services/performance_service.dart';
import '../providers/app_provider.dart';
import '../providers/ai_provider.dart';
import '../providers/values_provider.dart';
import '../providers/content_provider.dart';
import '../widgets/splash/splash_animation_controller.dart';
import '../widgets/splash/splash_logo_widget.dart';
import '../widgets/splash/splash_progress_widget.dart';

/// 应用启动页面 - 展示启动动画和初始化数据
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final SplashAnimationController _animationController;

  String _currentTask = '正在启动应用...';
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = SplashAnimationController(this);
    _startInitialization();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// 开始初始化
  Future<void> _startInitialization() async {
    // 启动Logo动画
    await _animationController.forwardLogo();

    // 延迟一下再启动文字动画
    await Future.delayed(const Duration(milliseconds: 300));
    _animationController.forwardText();

    // 开始初始化任务
    await _initializeApp();

    // 完成后跳转到主页
    if (mounted) {
      context.go(AppRoutes.home);
    }
  }

  /// 初始化应用
  Future<void> _initializeApp() async {
    try {
      final tasks = [
        ('正在初始化存储服务...', _initializeStorage),
        ('正在加载用户配置...', _initializeAppProvider),
        ('正在连接AI服务...', _initializeAIProvider),
        ('正在加载价值观配置...', _initializeValuesProvider),
        ('正在准备内容分析...', _initializeContentProvider),
        ('正在预加载数据...', _preloadData),
        ('正在优化性能...', _optimizePerformance),
      ];

      for (int i = 0; i < tasks.length; i++) {
        final (taskName, taskFunction) = tasks[i];

        setState(() {
          _currentTask = taskName;
          _progress = i / tasks.length;
        });

        await _animationController.animateProgress(_progress);

        await taskFunction();

        // 添加小延迟让用户看到进度
        await Future.delayed(const Duration(milliseconds: 300));
      }

      setState(() {
        _currentTask = '启动完成！';
        _progress = 1.0;
      });

      await _animationController.animateProgress(1.0);

      // 等待动画完成
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      setState(() {
        _currentTask = '启动失败: $e';
      });

      // 错误情况下延迟更长时间
      await Future.delayed(const Duration(seconds: 2));
    }
  }

  /// 初始化存储服务
  Future<void> _initializeStorage() async {
    // 存储服务在main中已初始化，这里可以做额外检查
    await Future.delayed(const Duration(milliseconds: 200));
  }

  /// 初始化应用Provider
  Future<void> _initializeAppProvider() async {
    final appProvider = context.read<AppProvider>();
    if (!appProvider.isInitialized) {
      await appProvider.initialize();
    }
  }

  /// 初始化AI Provider
  Future<void> _initializeAIProvider() async {
    final aiProvider = context.read<AIProvider>();
    if (!(aiProvider.data?.isInitialized ?? false)) {
      await aiProvider.initialize();
    }
  }

  /// 初始化价值观Provider
  Future<void> _initializeValuesProvider() async {
    final valuesProvider = context.read<ValuesProvider>();
    if (!(valuesProvider.data?.isInitialized ?? false)) {
      await valuesProvider.initialize();
    }
  }

  /// 初始化内容Provider
  Future<void> _initializeContentProvider() async {
    final contentProvider = context.read<ContentProvider>();
    if (!(contentProvider.data?.isInitialized ?? false)) {
      await contentProvider.initialize();
    }
  }

  /// 预加载数据
  Future<void> _preloadData() async {
    await PerformanceService().preloadData();
  }

  /// 优化性能
  Future<void> _optimizePerformance() async {
    // 清理不必要的缓存
    PerformanceService().clearAllCache();

    // 等待垃圾回收
    await Future.delayed(const Duration(milliseconds: 100));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8FBFF),
              Color(0xFFFFFFFF),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Logo区域
              SplashLogoWidget(
                logoScaleAnimation: _animationController.logoScaleAnimation,
                logoOpacityAnimation: _animationController.logoOpacityAnimation,
                textOpacityAnimation: _animationController.textOpacityAnimation,
                textSlideAnimation: _animationController.textSlideAnimation,
              ),

              const Spacer(),

              // 进度指示器区域
              SplashProgressWidget(
                currentTask: _currentTask,
                progressAnimation: _animationController.progressAnimation,
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
