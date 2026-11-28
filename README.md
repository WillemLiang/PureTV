# Pure TV

Android TV 启动器（launcher），Jetpack Compose 实现，自带媒体库（SMB/本地）、电视直播源、儿童分级与一机一码授权。

官网：https://puretv.online

本仓库只放**发布产物与安装物料**，不含源码。

| 项 | 值 |
| --- | --- |
| 包名 | `app.puretv.launcher` |
| 最低系统 | Android 8.0（API 26） |
| 目标 SDK | 34 |
| 授权 | 7 天试用；¥29 一次性买断，一机一码，不承诺跨设备迁移 |

## 目录

| 路径 | 用途 |
| --- | --- |
| `releases/v<版本>/` | 该版本的 APK、`SHA256SUMS.txt`、`notes.md` |
| `CHANGELOG.md` | 全部版本的变更记录 |
| `releases.json` | 机器可读版本清单（给脚本、官网、LLM 读） |
| `prompts/install-on-tv.md` | 交给 LLM 的安装提示词，粘贴即可让 AI 带你装 |
| `docs/install-manual.md` | 人工安装手册（adb / U 盘 / 文件管理器） |
| `docs/release-checklist.md` | 发版检查清单 |

## 版本

| 版本 | 日期 | versionCode | ABI | 大小 | SHA-256（前 16 位） | 文件 |
| --- | --- | --- | --- | --- | --- | --- |
| 1.0.1 | 2026-11-28 | 1 | arm64-v8a | 60.5 MiB | `76f31d96b6ab1e68` | `releases/v1.0.1/puretv-standard-arm64-v8a.apk` |
| 1.0.1 | 2026-11-28 | 1 | armeabi-v7a | 46.3 MiB | `f38c7bc2a19eaf38` | `releases/v1.0.1/puretv-standard-armeabi-v7a.apk` |

`universal` 包（99.8 MiB）超过 GitHub 单文件 100 MB 上限，不入库，只走官网直链。

## 下载

官网直链（始终指向最新版）：

- arm64-v8a：https://puretv.online/download/latest/puretv-standard-arm64-v8a.apk
- armeabi-v7a：https://puretv.online/download/latest/puretv-standard-armeabi-v7a.apk
- universal：https://puretv.online/download/latest/puretv-standard.apk
- 当前版本号：https://puretv.online/download/latest/version.txt（纯文本，如 `1.0.1`）

## 选哪个包

2019 年之后的主流电视盒子与电视（Sony BRAVIA、Shield、Chromecast with Google TV、小米电视等）都是 arm64，装 `arm64-v8a`。装错不会坏，只会报 `INSTALL_FAILED_NO_MATCHING_ABIS`，换另一个即可。拿不准就装 `universal`。

## 安装

三条路，按成功率排序：

1. **adb（最稳）**——电视开启开发者模式与网络调试，电脑上 `adb connect <电视IP>:5555`，再 `adb install -r <apk>`。详见 `docs/install-manual.md`。
2. **U 盘**——把 APK 拷到 FAT32 U 盘，用电视自带的文件管理器打开安装。
3. **第三方市场/推送工具**——在电视上装一个能传文件的应用市场，从手机上推。

`prompts/install-on-tv.md` 是把这套流程写成给 LLM 的提示词：把文件内容和你的电视型号一起丢给任意 AI，它会一步步带你走，并按报错码给处置办法。

## 校验

```bash
shasum -a 256 releases/v1.0.1/puretv-standard-arm64-v8a.apk
# 76f31d96b6ab1e6857fe77f3fb4d076487206dcab0e527d63e1503d766f54555

adb shell dumpsys package app.puretv.launcher | grep -E "versionName|versionCode"
# versionName=1.0.1  versionCode=1
```

## 发版

见 `docs/release-checklist.md`。发版顺序固定：先构建三档 APK → 上传 R2 `latest/` → 更新 `version.txt` → 回填本仓库 `releases/<版本>/` 与 `CHANGELOG.md` → 打 git tag `v<版本>`。

## 许可

见 `LICENSE`。构建产物仅授权在你拥有的设备上安装使用，不授权二次分发或反编译。
