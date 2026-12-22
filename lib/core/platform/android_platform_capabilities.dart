import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// API19 移植：Android 系统能力探测。
///
/// 目前只负责读取 `Build.VERSION.SDK_INT`，供 Dart 侧判断当前系统是否支持
/// 系统 AudioEffect（Equalizer / LoudnessEnhancer）。Android 4.4（API19）
/// 的 AudioFlinger 没有这些音效实现，just_audio 创建 AudioEffect 时会抛
/// IllegalArgumentException，导致后续 setUrl 无法完成并播放报错。
class AndroidPlatformCapabilities {
  static const MethodChannel _displayChannel = MethodChannel(
    'com.mconnect.mconnect/display',
  );

  static int? _sdkInt;

  /// 功能说明：返回已读取的 Android SDK 级别；尚未读取或非 Android 时为 null。
  @visibleForTesting
  static int? get sdkInt => _sdkInt;

  /// 功能说明：判断当前系统是否支持 Android AudioEffect 音效。
  /// 已知 SDK 低于 21 时返回 false；SDK 未知时按支持处理，保持原有行为。
  static bool get supportsAndroidAudioEffects {
    final sdkInt = _sdkInt;
    return sdkInt == null || sdkInt >= 21;
  }

  /// 功能说明：启动阶段通过 display 通道读取 Android SDK 级别。
  /// 非 Android 直接跳过；读取失败只记录日志，不阻断启动。
  static Future<void> initialize() async {
    if (!Platform.isAndroid) return;
    try {
      final value = await _displayChannel.invokeMethod<int>('getAndroidSdkInt');
      if (value != null && value > 0) {
        _sdkInt = value;
      }
    } catch (error) {
      debugPrint('AndroidPlatformCapabilities.initialize failed: $error');
    }
  }

  /// 功能说明：测试用，设置模拟的 SDK 级别或清空（传 null 视为未知）。
  @visibleForTesting
  static void setSdkIntForTest(int? sdkInt) {
    _sdkInt = sdkInt;
  }
}
