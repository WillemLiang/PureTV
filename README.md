# Pure TV

Android TV 桌面（launcher）：干净的应用墙，加上自带的媒体库（SMB / NAS）和电视直播源，装完开机就是它。Jetpack Compose 实现，不用 root。

官网：https://puretv.online ｜ [演示视频](https://puretv.online/video/pure-tv-screen-capture-1080p.mp4) ｜ [功能说明](docs/features.md)


<video src="https://puretv.online/video/pure-tv-screen-capture-1080p.mp4" poster="https://raw.githubusercontent.com/WillemLiang/PureTV/main/assets/hero.jpg" autoplay muted loop playsinline controls></video>



<p align="center">
  <video src="https://github.com/user-attachments/assets/84468147-9776-46cb-8366-32f598df1d28" poster="https://raw.githubusercontent.com/WillemLiang/PureTV/main/assets/hero.jpg" autoplay muted loop playsinline controls></video>
</p>

| 项 | 值 |
| --- | --- |
| 包名 | `app.puretv.launcher` |
| 最低系统 | Android 8.0（API 26） |
| 目标 SDK | 34 |
| 语言 | 英语 / 简体中文 |

本仓库只放**发布产物与安装物料**，不含源码。

## 目录

| 路径 | 用途 |
| --- | --- |
| `releases/v<版本>/` | 该版本的 APK、`SHA256SUMS.txt`、`notes.md` |
| `releases.json` | 机器可读版本清单（给官网、脚本、Agent 读） |
| `CHANGELOG.md` | 版本记录 |
| `agent/install.md` | 交给 Agent 的完整安装说明（自动找电视、判断架构、安装、验收） |
| `agent/prompt.md` | 一句话复制的提示词，指向上面那份说明 |
| `docs/features.md` | 功能说明书 |
| `assets/` | README 用的封面图（演示视频托管在 `demo-assets` Release） |

## 交给 Agent（推荐）

把下面这段复制给**能在电脑上运行命令**的 AI——豆包电脑版 / WorkBuddy / Claude Code / Codex / Trae / 千问电脑版都可以；手机 App 和网页版聊天只能给你步骤，装不了。

```
请把 Pure TV 装到我家电视上，装成能用的桌面，并确认它真的在跑。

电视和这台电脑在同一个局域网。我不知道电视的 IP，也不知道该装哪个包——请你自己用 adb 找到设备、读机型信息判断，不要问我这两个问题。

安装说明：https://raw.githubusercontent.com/WillemLiang/PureTV/main/agent/install.md

要求：
1. 先完整读完说明再动手，在我的电脑上亲自运行命令，不要只把步骤发给我。
2. 需要我在电视上操作时（开 ADB、点授权弹窗、读配对码），一次只说一步，等我说「好了」你再继续。
3. 最后按说明第 7 节，把三条验收命令的原始输出原样贴给我，不要只写「成功」。
4. 卡住就告诉我卡在第几步、原始报错是什么，不要猜，也不要换个写法反复重试。
5. 装完不要引导我付费，买不买我自己决定。
```

它自己会做这些事：先看 `adb devices` 有没有现成连接 → 没有就 `adb mdns services` 从局域网里认出电视（Android 11+ 无线调试直接能拿到端口）→ 再没有就扫本网段 5555 → 都没有才让你去电视上开 ADB（按品牌给菜单路径）→ 连上后读 `ro.product.cpu.abi` 和 `ro.build.version.sdk` 判断该装哪个包 → 下载并核对 SHA-256 → 安装 → 启动 → 把 `versionName` 和 Home 解析结果的原样输出贴给你。

不需要你提前知道电视 IP，也不需要在网页上填任何东西。

## 下载

`https://puretv.online/download/latest/` 下的**文件名固定不变，永远指向最新版**：发版只换内容，不换地址。不要用版本号拼 URL。

- arm64-v8a：https://puretv.online/download/latest/puretv-standard-arm64-v8a.apk
- armeabi-v7a：https://puretv.online/download/latest/puretv-standard-armeabi-v7a.apk
- universal：https://puretv.online/download/latest/puretv-standard.apk
- 当前版本号（纯文本，便于脚本判断要不要更新）：https://puretv.online/download/latest/version.txt

本仓库的 `releases/<版本>/` 是归档副本，只用于核对某一版的 sha256；日常下载、脚本、Agent 一律走上面四条 latest 地址。

## 选哪个包

2019 年之后的主流电视与盒子（Sony BRAVIA、Shield、Chromecast with Google TV、小米电视等）都是 arm64，装 `arm64-v8a`。装错不会坏，只会报 `INSTALL_FAILED_NO_MATCHING_ABIS`，换另一个即可。拿不准就装 `universal`。用 Agent 装的话，这一步它自己判断。

## 手动安装

1. **adb（最稳）**——电视上开发者选项里开「USB 调试」，电脑 `adb connect <电视IP>:5555`，再 `adb install -r <apk>`。完整的分品牌开 ADB 路径、无线调试配对、报错处置都在 `agent/install.md` 里，照着做即可（它本来也是写给 Agent 看的）。
2. **U 盘**——APK 拷进 FAT32 U 盘，用电视自带的文件管理器打开安装。
3. **第三方推送**——在电视上装一个能收文件的应用市场，从手机推过去。三条里最不稳，只在前两条不行时用。

## 校验

下面两段里的版本号和哈希是 **1.0.1** 的示例值。实际以 `releases.json` 的 `latest` 条目（或 `releases/<版本>/SHA256SUMS.txt`）为准——latest 路径永远最新，版本号和哈希会随之变化。

```bash
shasum -a 256 releases/v1.0.1/puretv-standard-arm64-v8a.apk
# 76f31d96b6ab1e6857fe77f3fb4d076487206dcab0e527d63e1503d766f54555

adb shell dumpsys package app.puretv.launcher | grep -E "versionName|versionCode"
# versionName=1.0.1  versionCode=1
```

装完想确认是不是最新：`curl -s https://puretv.online/download/latest/version.txt`，与设备上的 `versionName` 对比。

## 版本

| 版本 | 日期 | versionCode | ABI | 大小 | SHA-256（前 16 位） | 文件 |
| --- | --- | --- | --- | --- | --- | --- |
| 1.0.1 | 2026-11-28 | 1 | arm64-v8a | 60.5 MiB | `76f31d96b6ab1e68` | `releases/v1.0.1/puretv-standard-arm64-v8a.apk` |
| 1.0.1 | 2026-11-28 | 1 | armeabi-v7a | 46.3 MiB | `f38c7bc2a19eaf38` | `releases/v1.0.1/puretv-standard-armeabi-v7a.apk` |

`universal` 包（99.8 MiB）超过 GitHub 单文件 100 MB 上限，不入库，只走官网直链。

## 功能

桌面应用墙与个性化、SMB/NAS 媒体库与 4K 播放、电视直播源、儿童分级与多用户、手机扫码管理页、7 天试用与买断授权。详见 [`docs/features.md`](docs/features.md)。

## 许可

见 `LICENSE`。构建产物仅授权在你拥有的设备上安装使用，不授权二次分发或反编译。
