// API19 移植：Flutter 3.19 兼容扩展。
//
// 上游代码基于 Flutter 3.47 / Dart 3.13，使用了之后才引入的若干 API：
//   * `Color.withValues(alpha:)`（Flutter 3.27+）——3.19 只有 `withOpacity`；
//   * `Color.toARGB32()`（Flutter 3.27+）——3.19 只有 `value`；
//   * `Color.r/g/b/a` 浮点分量（Flutter 3.27+）——3.19 用 `red/green/blue/opacity`；
//   * `ColorScheme.surfaceContainer*` 系列（Flutter 3.22+）；
//   * `Theme.maybeBrightnessOf`（Flutter 3.27+）；
//   * `WidgetState` / `WidgetStateProperty`（Flutter 3.22+ 由 MaterialState 更名）；
//   * `Matrix4.translateByDouble/scaleByDouble`（vector_math 2.2+）。
//
// 通过 Dart 扩展方法 + 包装 getter，在不改业务语义的前提下把调用接到 3.19 的
// 等价实现上。所有扩展成员都标注“API19 移植”。

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' show Matrix4;

/// `Color` 的 3.19 兼容扩展。
extension ColorCompatExt on Color {
  /// 等价于 Flutter 3.27+ 的 `withValues(alpha: alpha)`。
  ///
  /// API19 移植：3.19 的 `withOpacity` 会按 8 位量化 alpha，效果与
  /// `withValues(alpha:)` 一致（0..1 浮点 → 0..255）。
  Color withValuesCompat(double alpha) {
    final clamped = alpha.clamp(0.0, 1.0).toDouble();
    return withOpacity(clamped);
  }

  /// 等价于 Flutter 3.27+ 的 `toARGB32()`。
  ///
  /// API19 移植：3.19 的 `value` 即 32 位 ARGB 整数。
  int toARGB32Compat() => value;

  /// 等价于 Flutter 3.27+ 的 `r`（0..1 浮点红分量）。
  ///
  /// API19 移植：3.19 用整数 `red`（0..255）。
  double get rCompat => red / 255.0;

  /// 等价于 Flutter 3.27+ 的 `g`。
  double get gCompat => green / 255.0;

  /// 等价于 Flutter 3.27+ 的 `b`。
  double get bCompat => blue / 255.0;

  /// 等价于 Flutter 3.27+ 的 `a`（0..1 浮点不透明度）。
  double get aCompat => opacity;
}

/// `ColorScheme` 的 3.19 兼容扩展（替代 3.22+ 新增的 surfaceContainer 系列）。
extension ColorSchemeCompatExt on ColorScheme {
  /// 替代 `surfaceContainerLowest`。
  Color get surfaceContainerLowestCompat => surface;

  /// 替代 `surfaceContainerLow`。
  Color get surfaceContainerLowCompat =>
      Color.alphaBlend(surfaceTint.withOpacity(0.05), surface);

  /// 替代 `surfaceContainer`。
  Color get surfaceContainerCompat =>
      Color.alphaBlend(surfaceTint.withOpacity(0.08), surface);

  /// 替代 `surfaceContainerHigh`。
  Color get surfaceContainerHighCompat =>
      Color.alphaBlend(surfaceTint.withOpacity(0.11), surface);

  /// 替代 `surfaceContainerHighest`。
  Color get surfaceContainerHighestCompat =>
      Color.alphaBlend(surfaceTint.withOpacity(0.16), surface);
}

/// `Theme` 的 3.19 兼容扩展。
extension ThemeCompatExt on ThemeData {
  /// 替代 `Theme.maybeBrightnessOf(context)`。
  ///
  /// API19 移植：3.19 没有该静态方法，等价做法是“有 Theme 就用 Theme，
  /// 否则按平台/默认亮度”；这里通过 `Brightness` 读取当前 ThemeData 亮度。
  Brightness get brightnessCompat => brightness;
}

/// `Brightness` 解析辅助：替代 `Theme.maybeBrightnessOf(context)`。
///
/// API19 移植：3.19 没有 `Theme.maybeOf` / `Theme.maybeBrightnessOf`，
/// 改为向上查找最近的 `Theme` widget；找不到时返回 `null`（与上游语义一致，
/// 由调用方决定是否按平台默认亮度兜底）。
Brightness? maybeBrightnessOfCompat(BuildContext context) =>
    context.findAncestorWidgetOfExactType<Theme>()?.data.brightness;

/// `Matrix4` 的 3.19 兼容扩展（替代 vector_math 2.2+ 的按 double 平移/缩放）。
extension Matrix4CompatExt on Matrix4 {
  /// 替代 `Matrix4.translateByDouble(x, y, z, w)`。
  void translateByDoubleCompat(double x, double y, double z, double w) {
    translate(x, y, z);
  }

  /// 替代 `Matrix4.scaleByDouble(x, y, z, w)`。
  void scaleByDoubleCompat(double x, double y, double z, double w) {
    scale(x, y, z);
  }
}

/// 兼容 `WidgetStateProperty`：3.19 里叫 `MaterialStateProperty`。
///
/// API19 移植：使用 `typedef` 让业务代码里的 `WidgetStateProperty<T>`
/// 直接指向 `MaterialStateProperty<T>`，行为完全一致。
typedef WidgetStateProperty<T> = MaterialStateProperty<T>;

/// 兼容 `WidgetStatePropertyAll`。
typedef WidgetStatePropertyAll<T> = MaterialStatePropertyAll<T>;

/// 兼容 `WidgetState`：3.19 里叫 `MaterialState`。
typedef WidgetState = MaterialState;

/// 兼容 `WidgetStatesController`。
typedef WidgetStatesController = MaterialStatesController;

/// 兼容 `ui.ImageFilter.isShaderFilterSupported`（3.19 无此 getter）。
///
/// API19 移植：3.19 没有该静态属性；用 CPU 侧可判断的近似实现——
/// Impeller/Skia 是否支持自定义着色器过滤器。3.19 上恒为 false 会让
/// GlassSurface 走无 BackdropFilter 的降级路径，这正是 API19 需要的。
bool isShaderFilterSupportedCompat() {
  return false;
}
