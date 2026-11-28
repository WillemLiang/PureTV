# 1.0.1 — 2026-11-28

versionCode `1` · 最低 Android 8.0（API 26）· targetSdk 34

## 产物

| 文件 | ABI | 大小 | SHA-256 |
| --- | --- | --- | --- |
| `puretv-standard-arm64-v8a.apk` | arm64-v8a | 63,414,514 B | `76f31d96b6ab1e6857fe77f3fb4d076487206dcab0e527d63e1503d766f54555` |
| `puretv-standard-armeabi-v7a.apk` | armeabi-v7a | 48,596,598 B | `f38c7bc2a19eaf3807fbf8ae2c049285c6d51468658f6a59abfecb366c899681` |
| `puretv-standard.apk` | universal | 104,663,117 B | `1e577cf19593659c9b21dcacf8a693b03086ab348039e464eced62dd1306f198` |

universal 未入库（超过 GitHub 100 MB 单文件上限），直链：
https://puretv.online/download/latest/puretv-standard.apk

## 变更

### 新增

- 播放器返回键三段式：首按提示「再按一次退出播放」，再按回详情页。
- 下单携带设备指纹，服务端按一机一码绑定，后台「设备」页可查。
- 手机管理页补封面与图标资源；新增 `library_player_back_to_exit` 文案（中/英）。

### 调整

- 顶栏长按不再跳转。
- 播放器 HUD 字幕行 nudgeX 微调，字幕 / 音轨 / 倍速间距对齐。
- 自适应图标改用 PNG 前景 + 新背景色。
- 手机端二级页返回、合集命名、双语条目统一；直播副标题去掉冗余前缀。

### 修复

- 手机页台标 404。
- 内置频道目录冷启动加倍退避重试。
- 分类页、合集页冗余入口清理。

## 已知问题

- `versionCode` 仍为 1，跨版本覆盖安装只能靠 `versionName` 区分；下一版必须递增。

## 校验

```bash
shasum -a 256 puretv-standard-arm64-v8a.apk
adb shell dumpsys package app.puretv.launcher | grep -E "versionName|versionCode"
```
