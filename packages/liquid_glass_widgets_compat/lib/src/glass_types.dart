// API19 移植：liquid_glass_widgets 本地兼容 shim 的数据类型。
//
// 这些类型与上游 liquid_glass_widgets 0.18.2 / 1.7.2 的公开类型保持同名、
// 同字段、同构造签名，确保业务代码与测试（按类型查找 widget、按字段断言）
// 无需改动。差异点：
//   * GlassQuality 保持 0.18.2 的 standard / premium 两个成员（1.7.2 新增的
//     minimal 在本项目中没有引用，且注释明确要求“不要改成 minimal”）；
//   * 去掉上游继承的 EquatableMixin / sealed（避免引入 equatable 依赖，
//     Dart 3.3 也尚未稳定支持 sealed class 的跨库继承）。

part of '../liquid_glass_widgets.dart';

/// 玻璃渲染质量等级（与上游 0.18.2 一致的两个成员）。
///
/// API19 移植：本 shim 内部不使用任何 FragmentProgram 着色器，
/// 但业务代码仍显式传入 `GlassQuality.standard`，因此保留该枚举。
enum GlassQuality {
  /// 轻量级（上游为标准着色器路径；本 shim 统一走无着色器降级）。
  standard,

  /// 高质量（上游为多通道折射；本 shim 统一走无着色器降级）。
  premium,
}

/// 底部胶囊栏“镂空放大镜”效果的遮罩质量（与上游 0.18.2 一致）。
enum MaskingQuality {
  /// 关闭遮罩效果：仅做颜色切换。
  off,

  /// 完整遮罩：双图层 + 果冻物理裁剪（本 shim 退化为简单颜色切换）。
  high,
}

/// 可液态玻璃化的形状基类（对应上游 `LiquidShape`）。
///
/// API19 移植：上游用 `sealed class ... with EquatableMixin`，本 shim 改为普通
/// 抽象类并直接继承 [ShapeBorder]，满足 `OutlinedBorder` 的接口即可被
/// [GlassContainer] 的 `shape` 字段接收。
abstract class LiquidShape extends OutlinedBorder {
  /// 构造一个液态玻璃形状。
  const LiquidShape({super.side = BorderSide.none});

  /// 该形状等价的标准 [OutlinedBorder]（用于生成路径与描边）。
  OutlinedBorder get equivalentOutlinedBorder;
}

/// 液态玻璃圆角超椭圆形状（对应上游 `LiquidRoundedSuperellipse`）。
///
/// 业务测试会断言 `shape.borderRadius`，字段名与类型必须保持 `double`。
class LiquidRoundedSuperellipse extends LiquidShape {
  /// 创建圆角超椭圆形状。
  const LiquidRoundedSuperellipse({
    required this.borderRadius,
    super.side = BorderSide.none,
  });

  /// 圆角半径（半径越大越接近胶囊/圆形）。
  final double borderRadius;

  @override
  OutlinedBorder get equivalentOutlinedBorder => RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
        side: side,
      );

  // API19 移植：Flutter 3.19 的 ShapeBorder 还要求实现 getInnerPath /
  // getOuterPath / paint（后续版本才提供默认实现），这里委托给等价的
  // RoundedRectangleBorder。

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      equivalentOutlinedBorder.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      equivalentOutlinedBorder.getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      equivalentOutlinedBorder.paint(canvas, rect, textDirection: textDirection);

  @override
  LiquidRoundedSuperellipse copyWith({
    BorderSide? side,
    double? borderRadius,
  }) {
    return LiquidRoundedSuperellipse(
      side: side ?? this.side,
      borderRadius: borderRadius ?? this.borderRadius,
    );
  }

  @override
  ShapeBorder scale(double t) {
    return LiquidRoundedSuperellipse(
      side: side.scale(t),
      borderRadius: borderRadius * t,
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is LiquidRoundedSuperellipse) {
      return LiquidRoundedSuperellipse(
        side: BorderSide.lerp(a.side, side, t),
        borderRadius: BorderRadius.lerp(
          BorderRadius.all(Radius.circular(a.borderRadius)),
          BorderRadius.all(Radius.circular(borderRadius)),
          t,
        )!.topLeft.x,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is LiquidRoundedSuperellipse) {
      return b.lerpFrom(this, t);
    }
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LiquidRoundedSuperellipse &&
          other.borderRadius == borderRadius &&
          other.side == side;

  @override
  int get hashCode => Object.hash(borderRadius, side);
}

/// 液态玻璃材质参数（对应上游 `LiquidGlassSettings`）。
///
/// API19 移植：上游构造参数较多（visibility / glassColor / lightAngle /
/// ambientStrength / refractiveIndex / glowIntensity 等），业务代码与测试只
/// 使用 thickness / blur / chromaticAberration / lightIntensity / saturation
/// 这几项；这里只保留被引用的字段，构造签名保持兼容。
class LiquidGlassSettings {
  /// 创建液态玻璃参数。
  const LiquidGlassSettings({
    this.thickness = 20,
    this.blur = 5,
    this.chromaticAberration = 0.01,
    this.lightIntensity = 0.5,
    this.saturation = 1.5,
    this.glassColor = const Color.fromARGB(0, 255, 255, 255),
  });

  /// 折射厚度（相当于玻璃边缘的“厚度感”）。
  final double thickness;

  /// 模糊半径（越大越朦胧）。
  final double blur;

  /// 色散强度（边缘彩边）。
  final double chromaticAberration;

  /// 高光强度。
  final double lightIntensity;

  /// 饱和度倍率。
  final double saturation;

  /// 玻璃底色（默认全透明）。
  final Color glassColor;

  /// 复制并替换部分参数。
  LiquidGlassSettings copyWith({
    double? thickness,
    double? blur,
    double? chromaticAberration,
    double? lightIntensity,
    double? saturation,
    Color? glassColor,
  }) {
    return LiquidGlassSettings(
      thickness: thickness ?? this.thickness,
      blur: blur ?? this.blur,
      chromaticAberration: chromaticAberration ?? this.chromaticAberration,
      lightIntensity: lightIntensity ?? this.lightIntensity,
      saturation: saturation ?? this.saturation,
      glassColor: glassColor ?? this.glassColor,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LiquidGlassSettings &&
          other.thickness == thickness &&
          other.blur == blur &&
          other.chromaticAberration == chromaticAberration &&
          other.lightIntensity == lightIntensity &&
          other.saturation == saturation &&
          other.glassColor == glassColor;

  @override
  int get hashCode => Object.hash(
        thickness,
        blur,
        chromaticAberration,
        lightIntensity,
        saturation,
        glassColor,
      );
}

/// 全局玻璃主题（对应上游 `GlassThemeData`）。
///
/// API19 移植：本 shim 不做多主题切换，仅保留占位类型以兼容
/// `LiquidGlassWidgets.wrap(theme: ...)` 的签名。
class GlassThemeData {
  /// 创建玻璃主题。
  const GlassThemeData({
    this.light,
    this.dark,
  });

  /// 亮色主题参数。
  final LiquidGlassSettings? light;

  /// 暗色主题参数。
  final LiquidGlassSettings? dark;
}
