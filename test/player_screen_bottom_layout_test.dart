import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mconnect/core/design/components/app_slider.dart';
import 'package:mconnect/features/comments/presentation/providers/comments_settings_provider.dart';
import 'package:mconnect/features/library/presentation/providers/my_playlists_provider.dart';
import 'package:mconnect/features/player/data/playback_keep_alive_service.dart';
import 'package:mconnect/features/player/data/playback_notification_service.dart';
import 'package:mconnect/features/player/presentation/providers/player_provider.dart';
import 'package:mconnect/features/player/presentation/screens/player_screen.dart';
import 'package:mconnect/models/artist.dart';
import 'package:mconnect/models/platform_type.dart';
import 'package:mconnect/models/song.dart';
import 'package:mconnect/platform/base/platform_registry.dart';

import 'fake_music_platform.dart';
import 'support/content_page_fakes.dart';

const _song = Song(
  id: 'song-1',
  platform: PlatformType.netease,
  name: '底部布局测试歌曲',
  artists: [Artist(id: 'a1', name: '歌手')],
);

/// 带一首正在播放歌曲的播放器，用于渲染播放页完整控制区。
class _SeededPlayer extends PlayerNotifier {
  _SeededPlayer()
    : super(
        audioController: IdleAudioController(),
        audioControllerFactory: IdleAudioController.new,
        keepAliveController: const NoopPlaybackKeepAliveController(),
        notificationController: const NoopPlaybackNotificationController(),
        stuckWatchdogInterval: Duration.zero,
      ) {
    state = state.copyWith(
      currentSong: _song,
      playlist: const [_song],
      currentIndex: 0,
    );
  }
}

/// 不触发 load 改 state 的歌单 notifier，避免选择器在测试里干扰播放页。
class _QuietMyPlaylists extends MyPlaylistsNotifier {
  @override
  Future<void> load() async {}
}

/// 挂载播放页；可在测试内先设置视口与系统安全区。
Future<void> _pumpPlayerScreen(WidgetTester tester) async {
  PlatformRegistry.register(FakeMusicPlatform());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        playerProvider.overrideWith((ref) => _SeededPlayer()),
        commentsSettingsStoreProvider.overrideWithValue(
          MemoryCommentsSettingsStore({'enabled': true}),
        ),
        myPlaylistsProvider.overrideWith((ref) => _QuietMyPlaylists()),
      ],
      child: const MaterialApp(home: PlayerScreen()),
    ),
  );
  await tester.pump();
}

/// 定位底部播放控制行（包含随机播放按钮的那一行）。
Finder _controlsRow() => find
    .ancestor(of: find.byIcon(Icons.shuffle), matching: find.byType(Row))
    .first;

void main() {
  testWidgets('内容不足一屏时控制区贴底，底部不再有大片空白', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(414, 840);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpPlayerScreen(tester);

    final controls = tester.getRect(_controlsRow());
    // 控制行下方只有固定的 12dp 尾部间距，其余多出来的高度全部留在内容上方。
    expect(
      controls.bottom,
      closeTo(840 - 12, 0.5),
      reason: '播放页控制区应贴住内容底边，不应像旧版居中布局那样在底部留出上百 dp 空白',
    );
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(
      scrollable.position.maxScrollExtent,
      0,
      reason: '内容不足一屏时不应产生竖向滚动',
    );
  });

  testWidgets('系统底部安全区被保留且不遮挡控制区', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(414, 736);
    tester.view.viewPadding = const FakeViewPadding(bottom: 24);
    // 键盘未弹出时系统 padding 与 viewPadding 一致，MediaQuery.paddingOf 读取的是 padding。
    tester.view.padding = const FakeViewPadding(bottom: 24);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetPadding);

    await _pumpPlayerScreen(tester);

    final controls = tester.getRect(_controlsRow());
    // 底部安全区由外层 Padding 扣掉：控制区底边应停在安全区上沿再往上的 12dp。
    expect(
      controls.bottom,
      closeTo(736 - 24 - 12, 0.5),
      reason: '控制区不得伸入高 24dp 的系统底部安全区，同时不应额外抬高留白',
    );
    expect(
      controls.bottom,
      lessThanOrEqualTo(736 - 24),
      reason: '播放控件必须完全位于系统安全区之上',
    );
    // 进度条等控件也应完整位于视口与安全区内。
    final slider = tester.getRect(find.byType(AppSlider));
    expect(slider.bottom, lessThanOrEqualTo(controls.top));
    expect(slider.bottom, lessThanOrEqualTo(736 - 24));
  });
}
