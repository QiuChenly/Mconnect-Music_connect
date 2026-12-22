package com.mconnect.mconnect

import android.content.Context
import androidx.multidex.MultiDex
import androidx.multidex.MultiDexApplication

/**
 * API19 移植：Android 4.4 的 Dalvik 不会自动加载 APK 里的 classes2.dex / classes3.dex
 * （framework 的 DexPathList 只把 APK 当单个 zip element 处理），必须在
 * attachBaseContext 最早期调用 MultiDex.install 解压并挂载附加 dex，否则 second dex
 * 中的类（包括插件注册的 Provider/Service）在启动阶段即 ClassNotFoundException。
 *
 * 上游 Manifest 用的是 `${applicationName}`（Flutter 模板默认解析为
 * android.app.Application），这里改为 MultiDexApplication 并在最早期安装 multidex。
 */
class MconnectApplication : MultiDexApplication() {
    override fun attachBaseContext(base: Context) {
        super.attachBaseContext(base)
        MultiDex.install(this)
    }
}
