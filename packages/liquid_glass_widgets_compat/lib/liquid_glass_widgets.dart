// API19 移植：liquid_glass_widgets 的本地兼容 shim 包。
//
// 上游 liquid_glass_widgets 1.7.2 要求 Flutter 3.41+ / Dart 3.11+（使用了
// dot-shorthands 等新语法），而 Flutter 3.19.6（Dart 3.3.4，官方最后支持
// API19 的稳定版）无法编译它；0.x 系列则全部要求 meta ^1.16+，与 SDK 锁定的
// meta 1.11.0 冲突。因此这里提供一个**不修改上游**的同名本地兼容包：
//   * 保留项目用到的全部公开类型名与构造签名
//     （GlassContainer / GlassTabBar.bottom / GlassTab / GlassAdaptiveScope /
//      LiquidGlassWidgets / LiquidRoundedSuperellipse / LiquidGlassSettings /
//      GlassQuality / MaskingQuality 等）；
//   * 内部走纯 Flutter 的降级渲染——无 FragmentProgram 着色器、无
//     BackdropFilter、无额外图层，保证 API19 设备上不会因为缺 GPU 能力而白屏
//     或掉帧；
//   * 外观退化为“半透明填充 + 细描边 + 阴影”的磨砂胶囊，交互语义与上游一致。
//
// 本文件按功能拆成若干 part，避免单文件超长。
library liquid_glass_widgets;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

part 'src/glass_types.dart';
part 'src/liquid_glass_setup.dart';
part 'src/glass_tab_bar.dart';
part 'src/glass_container.dart';
