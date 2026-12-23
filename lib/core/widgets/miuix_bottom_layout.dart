import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';

import '../theme/ui_style_provider.dart';
import 'floating_glass_nav_bar.dart';

/// Single source of truth for the Miuix floating bottom stack.
///
/// ## Why this exists
///
/// The mini player used to be positioned independently by the two route shells:
/// `home_screen.dart` placed it above the nav capsule (52 dp from the bottom)
/// while `AppRouteShell` dropped it flush to the bottom edge (0 dp). During a
/// push both shells are in the tree at once, so the mini player was painted at
/// two different heights and visibly jumped — the same class of bug as the
/// route-transition ghosting, which also came from two code paths disagreeing
/// about one widget's geometry.
///
/// Two hard-coded numbers are the defect; this class is the fix. Both shells now
/// read the same values, and the geometry cannot drift apart again.
///
/// ## Geometry (Miuix, text scale 1.0)
///
/// ```text
/// screen bottom
///   ^ navBottomMargin          36   (FloatingGlassNavBar.bottomMargin)
///   ^ nav capsule              52   (FloatingGlassNavBar.minBarHeight)
///   ^ playerGap                 8
///   ^ mini player capsule      48   (playerHeight)
///   --------------------------------
///   player bottom inset        96   = 36 + 52 + 8
///   content inset             144   = 96 + 48
/// ```
///
/// On the home route the nav capsule is mounted and the player sits above it at
/// the full 96 dp (glass) / 88 dp (material) inset. On secondary routes the nav
/// capsule is hidden, so the player drops to just above the system safe area
/// (`viewPadding.bottom + playerGap`) and the page content only reserves that
/// player zone — or just `viewPadding.bottom` when nothing is playing. Keeping
/// the 96 dp column on a secondary route left a blank band where the four nav
/// buttons used to be.
class MiuixBottomLayout {
  MiuixBottomLayout._();

  /// Height of the mini player when it is rendered as a floating capsule.
  ///
  /// Deliberately shorter than the nav capsule (52 dp) so the two read as
  /// distinct layers.
  static const double playerHeight = 48;

  /// Outer margin on the left and right of the player capsule.
  ///
  /// Smaller than [FloatingGlassNavBar.sideMargin] (36 dp) on purpose: the
  /// player capsule is meant to read as *longer* than the nav capsule.
  static const double playerSideMargin = 16;

  /// Clearance between the top of the nav capsule and the bottom of the player
  /// capsule.
  static const double playerGap = 8;

  /// Height of the nav capsule at the ambient text scale.
  static double navCapsuleHeight(BuildContext context) =>
      FloatingGlassNavBar.barHeight(context);

  /// Height of the Material bottom bar (`NavigationBar`).
  ///
  /// Matches Flutter's own default (`navigation_bar.dart` builds the bar with
  /// `height: 80.0`). It is a constant here because the player's inset has to be
  /// computable before the bar is laid out; `MaterialBottomLayout`'s own test
  /// asserts this equals the height the real widget reports, so a change in
  /// Flutter fails the test instead of silently re-introducing the overlap.
  static const double materialNavBarHeight = 80;

  /// Distance from the bottom edge of the screen to the bottom of the player
  /// capsule when the nav capsule is mounted.
  ///
  /// Depends only on the nav capsule's own geometry, never on whether the
  /// player itself is visible.
  static double playerBottomInset(BuildContext context) =>
      navBottomInset(context) + navCapsuleHeight(context) + playerGap;

  /// 没有底部导航胶囊时，播放器胶囊底边到屏幕底部的距离。
  ///
  /// 二级页（例如每日推荐、喜欢）隐藏了底部四个按钮；此时若仍沿用主页面
  /// “导航胶囊 + 间距 + 播放器”的高度，按钮位置会留下一整块空白。没有导航
  /// 胶囊时只保留系统底部安全区 `viewPadding.bottom` 与设计间隔 [playerGap]，
  /// 播放器紧贴安全区上方。
  static double playerBottomInsetWithoutNav(BuildContext context) =>
      MediaQuery.viewPaddingOf(context).bottom + playerGap;

  /// 按底栏是否挂载返回播放器胶囊的底部内边距。
  ///
  /// 有底栏：沿用各风格自己的完整底部几何（Material 80 + 8，Miuix 36 + 52 + 8）。
  /// 无底栏（二级页）：不再为已隐藏的导航胶囊保留高度，只留系统安全区 + 间距，
  /// 避免“按钮消失但占位还在”。
  static double playerBottomInsetFor(
    BuildContext context,
    DesignStyle style, {
    bool hasNavBar = true,
  }) {
    if (!hasNavBar) return playerBottomInsetWithoutNav(context);
    return style == UiStyle.material
        ? materialNavBarHeight +
              playerGap // 80 + 8 = 88
        : playerBottomInset(context); // 36 + 52 + 8 = 96
  }

  /// Total distance the floating stack reaches up from the bottom edge, i.e.
  /// the inset a page must reserve so its content is never covered.
  static double contentInset(BuildContext context) =>
      playerBottomInset(context) + playerHeight;

  /// 页面内容需要避让的底部净空（按风格、底栏与播放器状态计算）。
  ///
  /// * 有底部导航栏（主页面 `/`）：保持原有完整净空，不随播放器是否空闲变化，
  ///   这样主页面的导航栏 / 迷你播放器 / 占位维持原样。
  /// * 无底部导航栏且当前有歌（二级页播放中）：只避让播放器胶囊本身，不再包含
  ///   已隐藏的导航胶囊高度，列表可以向下扩展。
  /// * 无底部导航栏且当前无歌（二级页空闲）：只保留系统底部安全区
  ///   `viewPadding.bottom`，底部占位真正收起，内容扩展填满。
  static double contentInsetFor(
    BuildContext context,
    DesignStyle style, {
    required bool hasNavBar,
    bool hasPlayer = true,
  }) {
    if (hasNavBar) {
      return playerBottomInsetFor(context, style) + playerHeight;
    }
    if (!hasPlayer) {
      return MediaQuery.viewPaddingOf(context).bottom;
    }
    return playerBottomInsetWithoutNav(context) + playerHeight;
  }

  /// Distance from the bottom edge to the bottom of the nav capsule, including
  /// the device's bottom safe-area inset.
  ///
  /// Mirrors the padding `FloatingGlassNavBar.build` applies to itself.
  static double navBottomInset(BuildContext context) {
    final viewInset = MediaQuery.viewPaddingOf(context).bottom;
    final margin = viewInset > 0
        ? (defaultTargetPlatform == TargetPlatform.android
              ? FloatingGlassNavBar.androidBottomMargin
              : 0.0)
        : FloatingGlassNavBar.bottomMargin;
    return margin + viewInset;
  }
}
