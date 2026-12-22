// API19 移植：GlassContainer 的无着色器降级实现。
//
// 上游 GlassContainer 内部依赖 `LiquidGlassLayer` 的 FragmentProgram 着色器与
// BackdropFilter / Impeller。本 shim 保持相同构造签名（child / width / height /
// padding / margin / shape / settings / useOwnLayer / quality / clipBehavior /
// alignment / allowElevation / glowIntensity），渲染时只画一层半透明填充 +
// 细描边，不使用任何 BackdropFilter 或自定义着色器，避免 API19 设备上因 GPU
// 能力不足而出现白屏或掉帧。

part of '../liquid_glass_widgets.dart';

/// 液态玻璃容器（对应上游 `GlassContainer`）。
///
/// 测试会 `tester.widget<GlassContainer>(...)` 后读取 `shape` 字段并断言
/// `(shape as LiquidRoundedSuperellipse).borderRadius`，因此字段名与类型必须
/// 与上游一致。
class GlassContainer extends StatelessWidget {
  /// 创建玻璃容器。
  const GlassContainer({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.shape = const LiquidRoundedSuperellipse(borderRadius: 16),
    this.settings,
    this.useOwnLayer = false,
    this.quality,
    this.clipBehavior = Clip.none,
    this.alignment,
    this.allowElevation = false,
    this.glowIntensity = 0.0,
  });

  /// 容器内容。
  final Widget? child;

  /// 固定宽度（为空时由父约束决定）。
  final double? width;

  /// 固定高度（为空时由父约束决定）。
  final double? height;

  /// 内边距。
  final EdgeInsetsGeometry? padding;

  /// 外边距。
  final EdgeInsetsGeometry? margin;

  /// 形状（默认圆角 16 的超椭圆）。
  final LiquidShape shape;

  /// 玻璃材质参数。
  final LiquidGlassSettings? settings;

  /// 是否占用独立图层（shim 中仅作为语义保留，不实际建层）。
  final bool useOwnLayer;

  /// 渲染质量（shim 中所有等级都走同一降级路径）。
  final GlassQuality? quality;

  /// 子内容的裁剪方式。
  final Clip clipBehavior;

  /// 子内容在容器内的对齐方式。
  final AlignmentGeometry? alignment;

  /// 是否允许高光抬升（shim 中无效）。
  final bool allowElevation;

  /// 交互辉光强度（shim 中无效）。
  final double glowIntensity;

  /// 从形状推导圆角，用于 [BoxDecoration]（超椭圆退化为圆角矩形）。
  BorderRadiusGeometry _borderRadiusOf() {
    final border = shape.equivalentOutlinedBorder;
    if (border is RoundedRectangleBorder) {
      return border.borderRadius;
    }
    return BorderRadius.zero;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // API19 移植：无 BackdropFilter、无着色器。用一层低透明度填充 + 细描边
    // 模拟磨砂玻璃的“存在感”，颜色随明暗主题切换。
    final fill = isDark
        ? const Color(0x1FFFFFFF)
        : const Color(0x1A000000);
    final rim = isDark
        ? const Color(0x33FFFFFF)
        : const Color(0x26000000);

    Widget content = child ?? const SizedBox.shrink();
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    if (alignment != null) {
      content = Align(alignment: alignment!, child: content);
    }

    Widget container = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: _borderRadiusOf(),
        border: Border.all(color: rim, width: 1),
      ),
      child: content,
    );

    if (clipBehavior != Clip.none) {
      container = ClipRRect(
        borderRadius: _borderRadiusOf(),
        clipBehavior: clipBehavior,
        child: container,
      );
    }

    if (width != null || height != null) {
      container = SizedBox(width: width, height: height, child: container);
    }

    if (margin != null) {
      container = Padding(padding: margin!, child: container);
    }

    return container;
  }
}
