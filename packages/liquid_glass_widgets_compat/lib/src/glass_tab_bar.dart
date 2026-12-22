// API19 移植：GlassTabBar / GlassTab 的无着色器降级实现。
//
// 上游 GlassTabBar.bottom 由 AdaptiveLiquidGlassLayer（着色器）+
// AnimatedGlassIndicator（果冻物理 + 双图层放大镜）组成，在 API19 设备上既
// 缺少着色器支持，又会因为 BackdropFilter 采样带来额外开销。本 shim 保持
// **全部公开构造参数与字段名**（业务测试会读取 bar.barHeight / barBorderRadius /
// iconSize / horizontalPadding / spacing / quality / backgroundQuality /
// selectedIndex / tabs / unselectedIconColor / selectedIconColor 等），
// 渲染时退化为：半透明描边胶囊 + 一个指示器底的胶囊 + 四个 Tab 单元格。
// 不使用 BackdropFilter，不引入任何着色器，也不绘制“放大镜”第二层
// —— 否则 find.byIcon(...) 会命中两次或被测试判定为多余节点。

part of '../liquid_glass_widgets.dart';

/// 底部栏交互反馈行为（上游 0.18.2 的枚举，本 shim 只保留开关语义）。
enum GlassInteractionBehavior {
  /// 无交互反馈。
  none,

  /// 仅缩放反馈。
  scale,

  /// 仅辉光反馈。
  glow,

  /// 缩放 + 辉光（完整反馈）。
  full,
}

/// 底部栏 tab 的附加按钮配置（对应上游 `GlassBottomBarExtraButton`）。
class GlassBottomBarExtraButton {
  /// 创建附加按钮配置。
  const GlassBottomBarExtraButton({
    required this.icon,
    required this.onTap,
    required this.label,
    this.iconColor,
    this.size = 64,
  });

  /// 按钮图标。
  final Widget icon;

  /// 点击回调。
  final VoidCallback onTap;

  /// 无障碍标签。
  final String label;

  /// 图标颜色。
  final Color? iconColor;

  /// 按钮尺寸。
  final double size;
}

/// 底部栏单个 tab 的配置（对应上游 `GlassTab`）。
class GlassTab {
  /// 创建 tab 配置。
  const GlassTab({
    this.icon,
    this.activeIcon,
    this.label,
    this.semanticLabel,
    this.glowColor,
    this.thickness,
  }) : assert(
          icon != null || label != null,
          'GlassTab must have either an icon or label',
        );

  /// 未选中态图标（选中且未提供 activeIcon 时也用它）。
  final Widget? icon;

  /// 选中态图标。
  final Widget? activeIcon;

  /// 文字标签。
  final String? label;

  /// 无障碍朗读标签。
  final String? semanticLabel;

  /// 选中时的辉光颜色（shim 中无效）。
  final Color? glowColor;

  /// 选中时的描边粗细（shim 中无效）。
  final double? thickness;
}

/// 底部胶囊标签栏（对应上游 `GlassTabBar`）。
///
/// API19 移植：只保留 `bottom` 命名构造（项目只用到它），参数与上游 0.18.2
/// 完全同名；额外补上 1.7.2 才有的 `backgroundQuality` 字段——业务代码
/// `floating_glass_nav_bar.dart` 与测试都会引用它（测试断言
/// `bar.backgroundQuality == GlassQuality.standard`），没有它无法编译。
class GlassTabBar extends StatefulWidget {
  /// 创建底部标签栏。
  const GlassTabBar.bottom({
    required List<GlassTab> tabs,
    required int selectedIndex,
    required ValueChanged<int> onTabSelected,
    Key? key,
    GlassBottomBarExtraButton? extraButton,
    double spacing = 8,
    double horizontalPadding = 20,
    double verticalPadding = 20,
    double barHeight = 64,
    double barBorderRadius = _kDefaultBottomBorderRadius,
    EdgeInsetsGeometry tabPadding = const EdgeInsets.symmetric(horizontal: 4),
    double iconLabelSpacing = 4,
    bool enableBlend = true,
    double blendAmount = 10,
    LiquidGlassSettings? settings,
    bool showIndicator = true,
    Color? indicatorColor,
    LiquidGlassSettings? indicatorSettings,
    double indicatorPinchStrength = 0.4,
    Color? selectedIconColor,
    Color? unselectedIconColor,
    Color? selectedLabelColor,
    Color? unselectedLabelColor,
    double iconSize = 24,
    double labelFontSize = 11,
    TextStyle? textStyle,
    Duration glowDuration = const Duration(milliseconds: 300),
    double glowBlurRadius = 32,
    double glowSpreadRadius = 8,
    double glowOpacity = 0.6,
    GlassQuality? quality,
    GlassQuality? backgroundQuality,
    double magnification = 1.15,
    double innerBlur = 0.0,
    MaskingQuality maskingQuality = MaskingQuality.high,
    GlobalKey? backgroundKey,
    double? tabWidth,
    double? indicatorBorderRadius,
    EdgeInsetsGeometry indicatorExpansion =
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    Color? interactionGlowColor,
    double interactionGlowRadius = 1.5,
    GlassInteractionBehavior interactionBehavior =
        GlassInteractionBehavior.full,
    double pressScale = 1.04,
    bool platformViewBackdrop = false,
    bool adaptiveBrightness = false,
    ValueChanged<Brightness>? onBrightnessChanged,
    ValueListenable<Brightness>? brightnessOverride,
  }) : this._(
          key: key,
          tabs: tabs,
          selectedIndex: selectedIndex,
          onTabSelected: onTabSelected,
          extraButton: extraButton,
          spacing: spacing,
          horizontalPadding: horizontalPadding,
          verticalPadding: verticalPadding,
          barHeight: barHeight,
          barBorderRadius: barBorderRadius,
          tabPadding: tabPadding,
          iconLabelSpacing: iconLabelSpacing,
          enableBlend: enableBlend,
          blendAmount: blendAmount,
          settings: settings,
          showIndicator: showIndicator,
          indicatorColor: indicatorColor,
          indicatorSettings: indicatorSettings,
          indicatorPinchStrength: indicatorPinchStrength,
          selectedIconColor: selectedIconColor,
          unselectedIconColor: unselectedIconColor,
          selectedLabelColor: selectedLabelColor,
          unselectedLabelColor: unselectedLabelColor,
          iconSize: iconSize,
          labelFontSize: labelFontSize,
          textStyle: textStyle,
          glowDuration: glowDuration,
          glowBlurRadius: glowBlurRadius,
          glowSpreadRadius: glowSpreadRadius,
          glowOpacity: glowOpacity,
          quality: quality,
          backgroundQuality: backgroundQuality,
          magnification: magnification,
          innerBlur: innerBlur,
          maskingQuality: maskingQuality,
          backgroundKey: backgroundKey,
          tabWidth: tabWidth,
          indicatorBorderRadius: indicatorBorderRadius,
          indicatorExpansion: indicatorExpansion,
          interactionGlowColor: interactionGlowColor,
          interactionGlowRadius: interactionGlowRadius,
          interactionBehavior: interactionBehavior,
          pressScale: pressScale,
          platformViewBackdrop: platformViewBackdrop,
          adaptiveBrightness: adaptiveBrightness,
          onBrightnessChanged: onBrightnessChanged,
          brightnessOverride: brightnessOverride,
        );

  /// 统一内部构造。
  const GlassTabBar._({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
    this.extraButton,
    this.spacing = 8,
    this.horizontalPadding = 20,
    this.verticalPadding = 20,
    this.barHeight = 64,
    this.barBorderRadius = _kDefaultBottomBorderRadius,
    this.tabPadding = const EdgeInsets.symmetric(horizontal: 4),
    this.iconLabelSpacing = 4,
    this.enableBlend = true,
    this.blendAmount = 10,
    this.settings,
    this.showIndicator = true,
    this.indicatorColor,
    this.indicatorSettings,
    this.indicatorPinchStrength = 0.4,
    this.selectedIconColor,
    this.unselectedIconColor,
    this.selectedLabelColor,
    this.unselectedLabelColor,
    this.iconSize = 24,
    this.labelFontSize = 11,
    this.textStyle,
    this.glowDuration = const Duration(milliseconds: 300),
    this.glowBlurRadius = 32,
    this.glowSpreadRadius = 8,
    this.glowOpacity = 0.6,
    this.quality,
    this.backgroundQuality,
    this.magnification = 1.15,
    this.innerBlur = 0.0,
    this.maskingQuality = MaskingQuality.high,
    this.backgroundKey,
    this.tabWidth,
    this.indicatorBorderRadius,
    this.indicatorExpansion =
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.interactionGlowColor,
    this.interactionGlowRadius = 1.5,
    this.interactionBehavior = GlassInteractionBehavior.full,
    this.pressScale = 1.04,
    this.platformViewBackdrop = false,
    this.adaptiveBrightness = false,
    this.onBrightnessChanged,
    this.brightnessOverride,
  });

  /// 默认胶囊圆角（与上游一致）。
  static const double _kDefaultBottomBorderRadius = 32.0;

  /// tab 列表。
  final List<GlassTab> tabs;

  /// 当前选中的下标。
  final int selectedIndex;

  /// 点击某个 tab 时的回调。
  final ValueChanged<int> onTabSelected;

  /// 右侧附加按钮（可选）。
  final GlassBottomBarExtraButton? extraButton;

  /// 相邻 tab 间距。
  final double spacing;

  /// 胶囊左右内边距。
  final double horizontalPadding;

  /// 胶囊上下内边距。
  final double verticalPadding;

  /// 胶囊高度。
  final double barHeight;

  /// 胶囊圆角。
  final double barBorderRadius;

  /// 单个 tab 单元格内边距。
  final EdgeInsetsGeometry tabPadding;

  /// 图标与文字间距。
  final double iconLabelSpacing;

  /// 是否启用混合底色效果（shim 中无效）。
  final bool enableBlend;

  /// 混合强度（shim 中无效）。
  final double blendAmount;

  /// 玻璃参数。
  final LiquidGlassSettings? settings;

  /// 是否显示选中指示器背景。
  final bool showIndicator;

  /// 指示器颜色。
  final Color? indicatorColor;

  /// 指示器玻璃参数（shim 中无效）。
  final LiquidGlassSettings? indicatorSettings;

  /// 指示器果冻捏合强度（shim 中无效）。
  final double indicatorPinchStrength;

  /// 选中图标颜色。
  final Color? selectedIconColor;

  /// 未选中图标颜色。
  final Color? unselectedIconColor;

  /// 选中文字颜色。
  final Color? selectedLabelColor;

  /// 未选中文字颜色。
  final Color? unselectedLabelColor;

  /// 图标尺寸。
  final double iconSize;

  /// 文字字号。
  final double labelFontSize;

  /// 文字样式覆盖。
  final TextStyle? textStyle;

  /// 辉光动画时长（shim 中无效）。
  final Duration glowDuration;

  /// 辉光模糊半径（shim 中无效）。
  final double glowBlurRadius;

  /// 辉光扩散半径（shim 中无效）。
  final double glowSpreadRadius;

  /// 辉光不透明度（shim 中无效）。
  final double glowOpacity;

  /// 渲染质量（0.18.2 同名参数）。
  final GlassQuality? quality;

  /// 背景层质量（1.7.2 参数；测试会断言其值，必须保留）。
  final GlassQuality? backgroundQuality;

  /// 选中项放大倍率（shim 中无效）。
  final double magnification;

  /// 内部模糊（shim 中无效）。
  final double innerBlur;

  /// 遮罩质量（shim 中不改变行为）。
  final MaskingQuality maskingQuality;

  /// 背景 Key。
  final GlobalKey? backgroundKey;

  /// 固定 tab 宽度（为空时均分）。
  final double? tabWidth;

  /// 指示器圆角（为空时取胶囊圆角）。
  final double? indicatorBorderRadius;

  /// 指示器向外扩展量。
  final EdgeInsetsGeometry indicatorExpansion;

  /// 交互辉光颜色（shim 中无效）。
  final Color? interactionGlowColor;

  /// 交互辉光半径（shim 中无效）。
  final double interactionGlowRadius;

  /// 交互行为。
  final GlassInteractionBehavior interactionBehavior;

  /// 按压缩放（shim 中无效）。
  final double pressScale;

  /// 平台视图 backdrop（shim 中无效）。
  final bool platformViewBackdrop;

  /// 自适应亮度（shim 中无效）。
  final bool adaptiveBrightness;

  /// 亮度变化回调（shim 中无效）。
  final ValueChanged<Brightness>? onBrightnessChanged;

  /// 亮度覆盖（shim 中无效）。
  final ValueListenable<Brightness>? brightnessOverride;

  @override
  State<GlassTabBar> createState() => _GlassTabBarState();
}

/// `GlassTabBar` 的状态：只负责保持 widget 的 build 语义（无需动画控制器）。
class _GlassTabBarState extends State<GlassTabBar> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedIndex = widget.selectedIndex;

    // API19 移植：不使用 BackdropFilter，也不使用任何着色器；用半透明填充 +
    // 细描边 + 轻微阴影模拟“漂浮胶囊”。颜色从主题读取，确保明暗主题都成立。
    final isDark = theme.brightness == Brightness.dark;
    final capsuleFill = isDark
        ? const Color(0x2BFFFFFF)
        : const Color(0x33FFFFFF);
    final capsuleRim = isDark
        ? const Color(0x33FFFFFF)
        : const Color(0x26000000);
    final indicatorColor = widget.indicatorColor ??
        // API19 移植：Flutter 3.19 没有 withValues，改用 withOpacity。
        scheme.secondaryContainer.withOpacity(isDark ? 0.55 : 0.85);

    final bottomRadius = BorderRadius.circular(widget.barBorderRadius);

    return SizedBox(
      height: widget.barHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (widget.extraButton != null)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: _GlassExtraButton(config: widget.extraButton!),
            ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: capsuleFill,
                borderRadius: bottomRadius,
                border: Border.all(color: capsuleRim, width: 1),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.horizontalPadding,
                  vertical: widget.verticalPadding,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // 指示器背景：用 Positioned.fill + FractionallySizedBox
                    // 按选中下标定位，避免额外测量。
                    if (widget.showIndicator && widget.tabs.isNotEmpty)
                      _GlassIndicator(
                        index: selectedIndex,
                        count: widget.tabs.length,
                        spacing: widget.spacing,
                        color: indicatorColor,
                        radius: widget.indicatorBorderRadius ??
                            widget.barBorderRadius -
                                widget.horizontalPadding,
                        padding: widget.tabPadding,
                      ),
                    Row(
                      children: [
                        for (var i = 0; i < widget.tabs.length; i++)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: i == 0 ? 0 : widget.spacing / 2,
                                right: i == widget.tabs.length - 1
                                    ? 0
                                    : widget.spacing / 2,
                              ),
                              child: _GlassTabCell(
                                tab: widget.tabs[i],
                                selected: i == selectedIndex,
                                iconSize: widget.iconSize,
                                labelFontSize: widget.labelFontSize,
                                iconLabelSpacing: widget.iconLabelSpacing,
                                textStyle: widget.textStyle,
                                selectedIconColor: widget.selectedIconColor,
                                unselectedIconColor: widget.unselectedIconColor,
                                selectedLabelColor: widget.selectedLabelColor,
                                unselectedLabelColor:
                                    widget.unselectedLabelColor,
                                onTap: () => widget.onTabSelected(i),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 选中指示器背景（纯色胶囊，无动画）。
class _GlassIndicator extends StatelessWidget {
  /// 创建指示器背景。
  const _GlassIndicator({
    required this.index,
    required this.count,
    required this.spacing,
    required this.color,
    required this.radius,
    required this.padding,
  });

  /// 选中下标。
  final int index;

  /// tab 总数。
  final int count;

  /// tab 间距。
  final double spacing;

  /// 指示器颜色。
  final Color color;

  /// 指示器圆角。
  final double radius;

  /// tab 单元格内边距。
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final safeIndex = index.clamp(0, count - 1);
    final horizontalPadding = _horizontalOf(padding);
    return Positioned.fill(
      child: FractionallySizedBox(
        alignment: Alignment((safeIndex / (count - 1)) * 2 - 1, 0),
        widthFactor: 1 / count,
        heightFactor: 1,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(radius < 0 ? 0 : radius),
            ),
          ),
        ),
      ),
    );
  }

  /// 取出水平内边距（兼容 EdgeInsets 与 EdgeInsetsDirectional）。
  static double _horizontalOf(EdgeInsetsGeometry padding) {
    if (padding is EdgeInsets) {
      return (padding.left + padding.right) / 2;
    }
    return 0;
  }
}

/// 单个 tab 单元格：图标 + 文字，支持点击与语义。
class _GlassTabCell extends StatelessWidget {
  /// 创建 tab 单元格。
  const _GlassTabCell({
    required this.tab,
    required this.selected,
    required this.iconSize,
    required this.labelFontSize,
    required this.iconLabelSpacing,
    required this.textStyle,
    required this.selectedIconColor,
    required this.unselectedIconColor,
    required this.selectedLabelColor,
    required this.unselectedLabelColor,
    required this.onTap,
  });

  /// tab 配置。
  final GlassTab tab;

  /// 是否选中。
  final bool selected;

  /// 图标尺寸。
  final double iconSize;

  /// 文字字号。
  final double labelFontSize;

  /// 图标与文字间距。
  final double iconLabelSpacing;

  /// 文字样式覆盖。
  final TextStyle? textStyle;

  /// 选中图标颜色。
  final Color? selectedIconColor;

  /// 未选中图标颜色。
  final Color? unselectedIconColor;

  /// 选中文字颜色。
  final Color? selectedLabelColor;

  /// 未选中文字颜色。
  final Color? unselectedLabelColor;

  /// 点击回调。
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // API19 移植：与上游一致，图标颜色与文字颜色分别独立，测试会断言
    // `unselectedIconColor == scheme.onSurface.withValues(alpha: 0.72)`。
    final iconColor =
        selected ? selectedIconColor : unselectedIconColor;
    final labelColor = selected
        ? (selectedLabelColor ?? selectedIconColor)
        : (unselectedLabelColor ?? unselectedIconColor);
    final iconWidget = selected ? (tab.activeIcon ?? tab.icon) : tab.icon;

    return Semantics(
      button: true,
      selected: selected,
      label: tab.semanticLabel ?? tab.label ?? '',
      // API19 移植：把图标与文字合并进同一个语义节点，避免读屏重复朗读。
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (iconWidget != null)
                  ExcludeSemantics(
                    child: IconTheme(
                      data: IconThemeData(
                        color: iconColor,
                        size: iconSize,
                      ),
                      child: DefaultTextStyle(
                        style: DefaultTextStyle.of(context)
                            .style
                            .copyWith(color: iconColor),
                        child: iconWidget,
                      ),
                    ),
                  ),
                if (iconWidget != null && tab.label != null)
                  SizedBox(height: iconLabelSpacing),
                if (tab.label != null)
                  ExcludeSemantics(
                    child: Text(
                      tab.label!,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle ??
                          TextStyle(
                            color: labelColor,
                            fontSize: labelFontSize,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w500,
                          ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 右侧附加按钮（可选）。
class _GlassExtraButton extends StatelessWidget {
  /// 创建附加按钮。
  const _GlassExtraButton({required this.config});

  /// 按钮配置。
  final GlassBottomBarExtraButton config;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: config.size,
      height: config.size,
      child: Semantics(
        button: true,
        label: config.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: config.onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0x2BFFFFFF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x33FFFFFF), width: 1),
            ),
            child: Center(
              child: IconTheme(
                data: IconThemeData(color: config.iconColor),
                child: config.icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
