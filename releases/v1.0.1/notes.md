# 1.0.1 — 2026-11-28（2026-11-29 同版本重新构建）

versionCode `1` · 最低 Android 8.0（API 26）· targetSdk 34

## 产物

| 文件 | ABI | 大小 | SHA-256 |
| --- | --- | --- | --- |
| `puretv-standard-arm64-v8a.apk` | arm64-v8a | 63,420,022 B | `6e5f3c362486282a153c04e74385f2f73d480de0a725411ec3fb04dc48e099ff` |
| `puretv-standard-armeabi-v7a.apk` | armeabi-v7a | 48,602,106 B | `6cd71f8dd903e5f96e27ab5cece46398035c6369119c0a0760a55c8cdc94344a` |
| `puretv-standard.apk` | universal | 104,668,625 B | `df19a4f07eef70a003cb9d4b73bc01286813cfce0885a64f858b6bed07a623bf` |

universal 未入库（超过 GitHub 100 MB 单文件上限），直链：
https://puretv.online/download/latest/puretv-standard.apk

## 更新（2026-11-29，版本号与 versionCode 不变）

- 试用到期拦截：7 天试用结束后首页弹付费弹窗（¥29 · 一机一码 · 终身使用），按 BACK 关闭后按阶梯重提醒。
- 重提醒阶梯：第 1 次关闭后 60 秒、第 2 次 5 分钟、第 3 次起 15 分钟；到期超过 15 天仍未付费则锁定 5 分钟一弹，不再爬升。
- 到期前最后 24 小时顶部一条软提醒（可手动关闭，关闭后本次运行不再出现）。
- 从未联网的设备也能判定到期：首次启动写入本地 `trialStart`，按 `trialStart + 7 天` 兜底。
- 已购设备（本地有授权 token）不弹窗；播放中、熄屏、控制中心 / PIN / 系统设置面板打开时不弹。
- 本次为同版本重新构建：`versionCode` 仍为 1，靠下载时间与 SHA-256 区分新旧包。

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
