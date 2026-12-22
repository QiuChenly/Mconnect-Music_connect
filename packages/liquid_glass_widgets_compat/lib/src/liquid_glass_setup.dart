// API19 移植：liquid_glass_widgets 的入口类与自适应质量作用域。
//
// 对应上游 `LiquidGlassWidgets.wrap / initialize` 与 `GlassAdaptiveScope` /
// `GlassAdaptiveScopeConfig`。本 shim 不做着色器预热，也不做真实帧耗时
// 采样：作用域只负责把质量上限通过 InheritedWidget 向下传递，并在
// `wrap(adaptiveQuality: true)` 时按测试期望把 GlassAdaptiveScope 挂到树上。

part of '../liquid_glass_widgets.dart';

/// 质量变化原因（上游 0.18.2 的枚举，本 shim 只保留常用项）。
enum GlassQualityChangeReason {
  /// 初始值。
  initial,

  /// 预热完成后的首次定级。
  warmup,

  /// 运行时降级。
  degrade,

  /// 运行时回升。
  upgrade,
}

/// 自适应质量诊断数据（对应上游的 `GlassAdaptiveDiagnostic`）。
class GlassAdaptiveDiagnostic {
  /// 创建诊断数据。
  const GlassAdaptiveDiagnostic({
    this.p75Ms = 0,
    this.p95Ms = 0,
    this.sampleCount = 0,
  });

  /// 第 75 百分位帧耗时（毫秒）。
  final double p75Ms;

  /// 第 95 百分位帧耗时（毫秒）。
  final double p95Ms;

  /// 样本数量。
  final int sampleCount;
}

/// `GlassAdaptiveScope` 的配置（对应上游 `GlassAdaptiveScopeConfig`）。
class GlassAdaptiveScopeConfig {
  /// 创建自适应质量配置。
  const GlassAdaptiveScopeConfig({
    this.minQuality = GlassQuality.standard,
    this.maxQuality = GlassQuality.premium,
    this.initialQuality,
    this.targetFrameMs = 16,
    this.allowStepUp = true,
    this.warmupPremiumThresholdMs = 20.0,
    this.warmupStandardThresholdMs = 28.0,
    this.onQualityChanged,
    this.onDiagnostic,
    this.debugLogDiagnostics = false,
  });

  /// 允许降级到的最低质量。
  final GlassQuality minQuality;

  /// 允许达到的最高质量。
  final GlassQuality maxQuality;

  /// 初始质量（为空时由 maxQuality 决定）。
  final GlassQuality? initialQuality;

  /// 目标帧耗时（毫秒，60fps 为 16）。
  final int targetFrameMs;

  /// 是否允许在性能恢复后回升质量。
  final bool allowStepUp;

  /// 预热阶段判定 premium 的 P75 阈值。
  final double warmupPremiumThresholdMs;

  /// 预热阶段判定 standard 的 P75 阈值。
  final double warmupStandardThresholdMs;

  /// 质量变化回调。
  final void Function(GlassQuality from, GlassQuality to)? onQualityChanged;

  /// 诊断数据回调。
  final void Function(GlassAdaptiveDiagnostic diagnostic)? onDiagnostic;

  /// 是否打印诊断日志。
  final bool debugLogDiagnostics;
}

/// 自适应质量作用域（对应上游 `GlassAdaptiveScope`）。
///
/// API19 移植：上游是带帧耗时采样与多阶段状态机的 StatefulWidget；本 shim
/// 只保留 widget 类型（测试通过 `find.byType(GlassAdaptiveScope)` 断言其存在）
/// 以及向下传递质量上限的 InheritedWidget。因为不采样帧耗时，不会产生额外
/// 的调度开销。
class GlassAdaptiveScope extends StatefulWidget {
  /// 创建自适应质量作用域。
  const GlassAdaptiveScope({
    required this.child,
    this.minQuality = GlassQuality.standard,
    this.maxQuality = GlassQuality.premium,
    this.initialQuality,
    this.targetFrameMs = 16,
    this.allowStepUp = true,
    this.warmupPremiumThresholdMs = 20.0,
    this.warmupStandardThresholdMs = 28.0,
    this.onQualityChanged,
    this.onDiagnostic,
    this.debugLogDiagnostics = false,
    super.key,
  });

  /// 子组件树。
  final Widget child;

  /// 允许降级到的最低质量。
  final GlassQuality minQuality;

  /// 允许达到的最高质量。
  final GlassQuality maxQuality;

  /// 初始质量。
  final GlassQuality? initialQuality;

  /// 目标帧耗时（毫秒）。
  final int targetFrameMs;

  /// 是否允许回升质量。
  final bool allowStepUp;

  /// 预热阶段判定 premium 的 P75 阈值。
  final double warmupPremiumThresholdMs;

  /// 预热阶段判定 standard 的 P75 阈值。
  final double warmupStandardThresholdMs;

  /// 质量变化回调。
  final void Function(GlassQuality from, GlassQuality to)? onQualityChanged;

  /// 诊断数据回调。
  final void Function(GlassAdaptiveDiagnostic diagnostic)? onDiagnostic;

  /// 是否打印诊断日志。
  final bool debugLogDiagnostics;

  @override
  State<GlassAdaptiveScope> createState() => _GlassAdaptiveScopeState();
}

/// `GlassAdaptiveScope` 的状态：固化初始质量并向下传递。
class _GlassAdaptiveScopeState extends State<GlassAdaptiveScope> {
  /// 当前生效的质量上限。
  late GlassQuality _quality;

  @override
  void initState() {
    super.initState();
    _quality = widget.initialQuality ?? widget.maxQuality;
  }

  @override
  void didUpdateWidget(GlassAdaptiveScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.maxQuality != widget.maxQuality ||
        oldWidget.initialQuality != widget.initialQuality) {
      _quality = widget.initialQuality ?? widget.maxQuality;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _GlassAdaptiveScopeInherited(
      quality: _quality,
      child: widget.child,
    );
  }
}

/// 向下传递当前质量上限的 InheritedWidget。
class _GlassAdaptiveScopeInherited extends InheritedWidget {
  /// 创建继承数据。
  const _GlassAdaptiveScopeInherited({
    required this.quality,
    required super.child,
  });

  /// 当前质量上限。
  final GlassQuality quality;

  @override
  bool updateShouldNotify(_GlassAdaptiveScopeInherited oldWidget) =>
      oldWidget.quality != quality;
}

/// 读取当前 `GlassAdaptiveScope` 质量上限的工具方法。
GlassQuality glassAdaptiveQualityOf(BuildContext context) {
  final inherited = context
      .dependOnInheritedWidgetOfExactType<_GlassAdaptiveScopeInherited>();
  return inherited?.quality ?? GlassQuality.premium;
}

/// 液态玻璃组件库的入口类（对应上游 `LiquidGlassWidgets`）。
///
/// API19 移植：上游 `initialize()` 会预热 FragmentProgram 着色器并注册
/// 性能监控；本 shim 没有任何着色器资源，`initialize()` 直接返回，
/// 保留该方法是让 `main.dart` 的预热调用无需改动。
class LiquidGlassWidgets {
  LiquidGlassWidgets._();

  /// 全局玻璃参数覆盖（上游同名字段）。
  static LiquidGlassSettings? globalSettings;

  /// 是否尊重系统“减弱动态效果/降低透明度”设置。
  static bool respectSystemAccessibility = true;

  /// 初始化（本 shim 为空实现：无着色器可预热）。
  static Future<void> initialize({
    bool enablePerformanceMonitor = true,
  }) async {
    // API19 移植：shim 不含 FragmentProgram 着色器，无需预热，直接返回。
  }

  /// 用液态玻璃基础设施包裹 [child]。
  ///
  /// [adaptiveQuality] 为 true 时插入根级 [GlassAdaptiveScope]（测试会断言
  /// `find.byType(GlassAdaptiveScope)` 在玻璃风格下存在、平面风格下不存在）。
  /// [brightnessResolver] 在本 shim 中仅作签名兼容，不参与渲染。
  static Widget wrap({
    required Widget child,
    GlassThemeData? theme,
    bool respectSystemAccessibility = true,
    bool adaptiveQuality = false,
    GlassAdaptiveScopeConfig? adaptiveConfig,
    Brightness? Function(BuildContext)? brightnessResolver,
  }) {
    LiquidGlassWidgets.respectSystemAccessibility = respectSystemAccessibility;

    Widget result = child;

    if (adaptiveQuality) {
      final config = adaptiveConfig ?? const GlassAdaptiveScopeConfig();
      result = GlassAdaptiveScope(
        minQuality: config.minQuality,
        maxQuality: config.maxQuality,
        initialQuality: config.initialQuality,
        targetFrameMs: config.targetFrameMs,
        allowStepUp: config.allowStepUp,
        warmupPremiumThresholdMs: config.warmupPremiumThresholdMs,
        warmupStandardThresholdMs: config.warmupStandardThresholdMs,
        onQualityChanged: config.onQualityChanged,
        onDiagnostic: config.onDiagnostic,
        debugLogDiagnostics: config.debugLogDiagnostics,
        child: result,
      );
    }

    return result;
  }
}
