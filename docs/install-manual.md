# Pure TV 安装手册

包名 `app.puretv.launcher`，最低 Android 8.0（API 26）。装完是 7 天试用，不影响安装。

## 0. 先选包

| 电视 | 装哪个 |
| --- | --- |
| 2019 年后的主流电视 / 盒子（Sony BRAVIA、NVIDIA Shield、Chromecast with Google TV、小米电视、TCL、海信等） | `arm64-v8a` |
| 老一些的盒子（部分 2017 年前机型） | `armeabi-v7a` |
| 拿不准 | `universal`（体积大，最不会出错） |

装错只会报 `INSTALL_FAILED_NO_MATCHING_ABIS`，不会损坏设备，换一个即可。

## 1. adb（推荐）

### 1.1 准备

- 电视与电脑在同一局域网（不要用访客网络，部分路由器开 AP 隔离会互相看不到）。
- 电脑上装好 platform-tools：`adb version` 有输出即可。

### 1.2 电视端

1. 设置 → 关于 / 关于本机 → 连点「版本号」或「内部版本号」7 次，提示"已成为开发者"。各厂菜单名不同，找带"版本"字样的条目即可。
2. 设置 → 系统 → 开发者选项 → 打开「USB 调试」；能找到「网络调试 / adb over network」也一并打开。
3. 设置 → 网络 → 当前连接 → 记下 IP，形如 `192.168.1.23`。

### 1.3 连接与安装

```bash
adb connect 192.168.1.23:5555
adb devices                     # 应显示 <IP>:5555  device
```

首次连接电视会弹「允许 USB 调试吗」，用遥控器点允许（能勾"一律允许"就勾上）。

```bash
adb install -r puretv-standard-arm64-v8a.apk
adb shell dumpsys package app.puretv.launcher | grep -E "versionName|versionCode"
# versionName=1.0.1  versionCode=1
adb shell monkey -p app.puretv.launcher -c android.intent.category.LEANBACK_LAUNCHER 1
```

最后一步是启动一次，确认不闪退。

### 1.4 设默认桌面（可选）

电视：设置 → 应用 → 默认应用 → 主屏幕 → 选 Pure TV。不要用 adb 命令改，各机型实现差异大。

## 2. U 盘

1. U 盘格式化成 FAT32，APK 放根目录，文件名保持英文。
2. 电视打开自带的媒体 / 文件管理 / USB 入口，点 APK 安装。
3. 提示"不允许安装未知来源应用"时，去 设置 → 安全 → 未知来源，给这个文件管理器授权。
4. 装完到 设置 → 应用 → Pure TV 核对版本 1.0.1。

## 3. 第三方推送

A、B 都不行时的兜底。在电视上装一个能从手机传文件的应用市场/助手，把 APK 推过去。传完先核对文件大小（60.5 / 46.3 / 99.8 MiB）再安装。

## 4. 常见报错

| 报错 | 原因 | 处置 |
| --- | --- | --- |
| `INSTALL_FAILED_NO_MATCHING_ABIS` | 架构不匹配 | 换 v7a 或 universal |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | 旧版签名不同 | `adb uninstall app.puretv.launcher` 后再装，**会清应用数据** |
| `INSTALL_FAILED_VERSION_DOWNGRADE` | 装的是低版本 | 确认要回退后 `adb install -r -d <apk>` |
| `INSTALL_FAILED_INSUFFICIENT_STORAGE` | 空间不足 | 清缓存 / 卸应用 |
| `INSTALL_FAILED_OLDER_SDK` | 系统 < 8.0 | 本应用不支持 |
| `INSTALL_PARSE_FAILED_NO_CERTIFICATES` | 包损坏 | 重下，核对 SHA-256 |
| `device unauthorized` | 授权弹窗没点 | 电视上点允许；仍不行就 `adb kill-server` 重连 |
| `device offline` | 连接失效 | `adb disconnect` → `adb kill-server` → `adb connect` |
| `Connection refused` | 网络调试没开 / IP 变了 / 不同网段 | 逐项排查 |
| 装完闪退 | 运行期崩溃 | `adb logcat -d | grep -i puretv | tail -50` |

## 5. 校验文件完整性

```bash
shasum -a 256 puretv-standard-arm64-v8a.apk
# 76f31d96b6ab1e6857fe77f3fb4d076487206dcab0e527d63e1503d766f54555
```

与 `releases/<版本>/SHA256SUMS.txt` 比对，不一致就是下载被截断或改写过。
