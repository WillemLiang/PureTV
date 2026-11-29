# Pure TV · 交给 Agent 的安装说明

这份文件是写给**能在这台电脑上执行命令的 Agent** 的，不是写给普通用户的步骤清单。
你的任务：把 Pure TV 装到用户局域网里的那台电视上，设成桌面，并确认它真的在运行。

规则只有一条：**你自己去找电视、自己判断该装哪个包、自己运行命令。** 不要把「电视 IP 是多少」「你要装哪个 APK」丢回给用户。用户只负责在电视上按遥控器。

---

## 0. 开局自检

先确认工具链，缺什么装什么（装之前告诉用户你会装，装完继续，不要因此停下来等确认）。

```bash
adb version
```

- macOS：`brew install android-platform-tools`（已装 Homebrew 时）
- Debian/Ubuntu：`sudo apt install android-tools-adb`
- Windows：`winget install Google.PlatformTools`，之后用 `adb`；本文所有 `adb shell "..."` 在 PowerShell 里原样可用
- 都没有包管理器时：从 https://developer.android.com/tools/releases/platform-tools 下载解压，把 `platform-tools` 加进 PATH

然后重启服务端，避免旧连接残留：

```bash
adb kill-server && adb start-server
```

记录下来源：`uname -s`（Windows 用 `$PSVersionTable.OS`）。后面所有命令按平台分支。

---

## 1. 自己找到电视（这一步禁止向用户要 IP）

按 A → B → C → D 顺序试，某一步成功就进第 2 步。

### A. 可能已经连着

```bash
adb devices -l
```

输出里有 `xxxx device` 且 `model:` 看起来是电视/盒子，就直接用它，`export ANDROID_SERIAL=xxxx`（Windows：`$env:ANDROID_SERIAL="xxxx"`）。

出现 `unauthorized`：电视上弹了「允许 USB 调试吗」，让用户用遥控器选**允许**（能勾「一律允许」就勾上），然后重跑 A。
出现 `offline`：`adb disconnect` → `adb kill-server` → 重跑 A。

### B. mDNS 自动发现（首选，不用 IP）

Android 11 起的「无线调试」会把设备名和端口广播到局域网，adb 自带发现：

```bash
adb mdns services
```

输出形如：

```
List of discovered mdns services
adb-4421XXXX-YYYYYY  _adb-tls-connect._tcp  192.168.1.23:41235
adb-4421XXXX-YYYYYY  _adb-tls-pairing._tcp  192.168.1.23:37119
```

- 有 `_adb-tls-connect._tcp` → 直接 `adb connect 192.168.1.23:41235`（**端口是它给的那个，不要自己拼 5555**）
- 有 `_adb._tcp`（老式网络调试）→ `adb connect 192.168.1.23:5555`
- 只有 `_adb-tls-pairing._tcp` → 走第 1.5 节的配对流程

`adb mdns services` 列表为空是正常的（很多国产固件不广播），继续 C。

### C. 扫本网段的 5555

先拿本机网段：

```bash
# macOS
ipconfig getifaddr en0 || ipconfig getifaddr en1
# Linux
ip route get 1.1.1.1 | awk '{print $7}'
# Windows
(Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.IPAddress -notlike "127.*"}).IPAddress
```

得到形如 `192.168.1.37`，网段是 `192.168.1.0/24`。并行探 254 个地址的 5555（只做 TCP 连接探测，不改任何东西，10 秒内跑完）：

```bash
# macOS（BSD nc 用 -G 设连接超时）
net=192.168.1
for i in $(seq 1 254); do
  ( nc -G 1 -z $net.$i 5555 2>/dev/null && echo "FOUND $net.$i:5555" ) &
done
wait
```

```bash
# Linux（GNU nc 用 -w）
net=192.168.1
for i in $(seq 1 254); do
  ( nc -w 1 -z $net.$i 5555 2>/dev/null && echo "FOUND $net.$i:5555" ) &
done
wait
```

```powershell
# Windows
$net = "192.168.1"
1..254 | ForEach-Object -Parallel {
  if (Test-NetConnection "$using:net.$_" -Port 5555 -WarningAction SilentlyContinue -InformationLevel Quiet) { "FOUND $using:net.$_:5555" }
} -ThrottleLimit 64
```

有 `FOUND` 就 `adb connect <ip>:5555`。一个都没有 → 说明电视没开网络调试，进 D。

### D. 让用户在电视上开 ADB（只有这一步需要用户动手）

先说清楚要做什么，然后**一次只给一步**，等用户回话。找不到菜单时，让用户把「关于」下面的条目念给你，你判断该点哪个。

| 品牌 / 系统 | 开 ADB 的路 |
| --- | --- |
| 原生 Android TV / Google TV（索尼、Shield、Chromecast） | 设置 → 系统 → 关于 → 连按「内部版本号」（Build，不是「Android 版本」）7 次 → 返回 → 开发者选项 → 打开「USB 调试」 |
| 小米 / Redmi | 设置 → 关于 → 连按「产品型号」→ 设置 → 账号与安全 → 打开「ADB 调试」和「安装未知来源的应用」 |
| 部分小米机型 | 设置 → 关于 → 「本机信息」→ 遥控器按 上 下 左 右 → 底部出现「更多」→ 打开 ADB |
| TCL | 设置 → 设备偏好设置 → 关于 → 连按「内部版本号」7 次 → 开发者选项 → 打开「USB 调试」 |
| 创维 / 酷开 | 设置 → 系统 → 关于本机 → 「设备型号」→ 遥控器按 上 上 右 右 再确认 → 开发者选项 → 打开「USB 调试」 |
| 海信 / 海尔 | 按电视机身上的信号源键 → 遥控器按 左 左 上 右 → 工厂菜单 → 只把「ADB 调试开关」设为开，别动其它项 |
| 康佳 | 设置 → 关于 → 连按「版本号」7 次 → 开发者选项 → 打开「USB 调试」 |

IP 一般在：设置 → 网络 → 当前连接（或「已连接的网络」），有的机型在这一页最下面。

开完让用户回一句「好了」，回到 A / B / C 重试。

### 1.5 只有「无线调试」的电视（Android 11+，常见于索尼 Android 14、TCL 部分固件）

这类电视没有 USB 调试 / 网络调试开关，第一次必须配对，`adb connect :5555` 一定失败。流程：

1. 电视：开发者选项 → 无线调试 → 打开 → 「使用配对码配对设备」，电视上会显示 `IP:端口` 和一个 6 位配对码（**配对端口**）
2. 电脑：

   ```bash
   adb pair 192.168.1.23:37119
   # 终端提示 Enter pairing code: 时输入电视上的 6 位码
   # 也可以一条命令带码：adb pair 192.168.1.23:37119 123456
   ```

3. 配对成功后回到无线调试主页，取那一页显示的 `IP:端口`（**和配对端口不是同一个**）：

   ```bash
   adb connect 192.168.1.23:41235
   ```

4. 想以后固定用 5555（可选，需要电视允许）：

   ```bash
   adb tcpip 5555
   ```

没有配对码入口的机型（部分 TCL）：只能先用数据线把电视连到电脑、授权一次，再 `adb tcpip 5555`。这种情况直接告诉用户需要一根 USB 线，别绕。

---

## 2. 确认设备身份和能力（决定后面装什么）

```bash
adb -s "$ANDROID_SERIAL" shell getprop ro.product.manufacturer
adb -s "$ANDROID_SERIAL" shell getprop ro.product.model
adb -s "$ANDROID_SERIAL" shell getprop ro.build.version.release
adb -s "$ANDROID_SERIAL" shell getprop ro.build.version.sdk
adb -s "$ANDROID_SERIAL" shell getprop ro.product.cpu.abi
```

判定：

- `sdk` 小于 `26`（Android 8.0 以下）→ 直接停，告诉用户这台电视不支持，不要尝试安装。
- `abi`：
  - 含 `arm64` → 装 `arm64-v8a`
  - 含 `armeabi-v7a` 或 `armeabi` → 装 `armeabi-v7a`
  - 含 `x86` / `x86_64` → 没有对应包（模拟器或 Intel 电视盒），告知不支持

把 `型号 / Android 版本 / abi` 记下来，最后总结要用。

---

## 3. 自己选包（禁止问用户「装哪个」）

下载地址只有一组：`/download/latest/` 下**文件名固定不变、内容永远是最新版**。不要用版本号拼 URL，也不要去猜文件名。

```
https://puretv.online/download/latest/puretv-standard-arm64-v8a.apk
https://puretv.online/download/latest/puretv-standard-armeabi-v7a.apk
https://puretv.online/download/latest/puretv-standard.apk
https://puretv.online/download/latest/version.txt
```

第 2 步的 abi 决定文件名：`arm64` → `-arm64-v8a`；`armeabi` → `-armeabi-v7a`；装不上或不确定 → `universal`。

版本号和 sha256 现取，不要背、不要凭印象：

```bash
curl -fsSL https://raw.githubusercontent.com/WillemLiang/PureTV/main/releases.json
```

取 `latest` 字段那一版的 `artifacts[]`，按 abi 找 `sha256`；`url` 就是上面那四条 latest 地址（归档路径只用于核对，别拿它下载）。

raw 拉不到时的兜底顺序：

1. `curl -s https://puretv.online/download/latest/version.txt` 得到当前版本号
2. `curl -fsSL https://raw.githubusercontent.com/WillemLiang/PureTV/main/releases/v<版本>/SHA256SUMS.txt` 取该版哈希
3. 两条都失败就停下告诉用户「拿不到校验值」，不要跳过校验直接装

---

## 4. 下载并校验

```bash
curl -fL --progress-bar -o /tmp/puretv.apk "<url>"
```

校验（**必须比，不要跳过**；不通过就重下一次，还不通过就停）：

```bash
# macOS
shasum -a 256 /tmp/puretv.apk
# Linux / Windows(Git Bash)
sha256sum /tmp/puretv.apk
```

和不 `sha256` 一致才继续。也不要用 `unzip -l` 之类的旁证替代。

---

## 5. 安装

```bash
adb -s "$ANDROID_SERIAL" install -r /tmp/puretv.apk
```

看到 `Success` 才算装上。`Performing Streamed Install` 后面那行才是结果。

---

## 6. 启动，并问用户是否设成桌面

先启动一次，确认不闪退：

```bash
adb -s "$ANDROID_SERIAL" shell am start -W -n app.puretv.launcher/.MainActivity
```

- `Status: ok` 且电视上出现 Pure TV 首页 → 继续
- `Error type 3`（Activity 不存在）→ 安装不完整，重装
- `Status: timeout` 或启动后立刻回原桌面 → 取日志，见第 8 节

设成默认桌面（会改 Home 键行为，**先问用户一句**，得到同意再执行）：

```bash
adb -s "$ANDROID_SERIAL" shell cmd package set-home-activity app.puretv.launcher/.MainActivity
```

失败（权限或系统版本限制）时，不要硬试别的命令，让用户在电视里选：设置 → 应用 → 默认应用 → 主屏幕 → Pure TV。

---

## 7. 验收（把这三条命令的原始输出原样贴给用户）

```bash
adb -s "$ANDROID_SERIAL" shell dumpsys package app.puretv.launcher | grep -E "versionName|versionCode"
adb -s "$ANDROID_SERIAL" shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME"
adb -s "$ANDROID_SERIAL" shell "dumpsys window | grep -E 'mCurrentFocus|mFocusedApp'"
```

判定标准：

- 第一条的 `versionName` 要等于 `https://puretv.online/download/latest/version.txt` 返回的值（latest 永远最新，不要拿写死的旧版本号当标准）
- 第二条解析结果应为 `app.puretv.launcher/.MainActivity`（设成了桌面时）
- 第三条里出现 `app.puretv.launcher` 说明它当前在前台

三条都过 → 成功。任何一条不过 → 按第 8 节处理，不要写「应该装好了」。

---

## 8. 失败处置

| 现象 / 原始报错 | 你该做什么 |
| --- | --- |
| `INSTALL_FAILED_NO_MATCHING_ABIS` | abi 判断错了，换 `universal` 再装 |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | 已装过同包名不同签名的版本。**先告知用户会清掉应用数据和本机授权状态**，同意后 `adb uninstall app.puretv.launcher` 再装 |
| `INSTALL_FAILED_VERSION_DOWNGRADE` | 装的是更低版本。确认用户有意回退后 `adb install -r -d /tmp/puretv.apk` |
| `INSTALL_FAILED_INSUFFICIENT_STORAGE` | 电视空间不足，让用户清缓存/卸载无用应用，再重装 |
| `INSTALL_FAILED_OLDER_SDK` | 系统低于 Android 8.0，停 |
| `INSTALL_PARSE_FAILED_*` | 包损坏或被改写，重下并核对 sha256 |
| `adb: device unauthorized` | 电视上点「允许」，或撤销授权后重连 |
| `adb: device offline` | `adb disconnect` → `adb kill-server` → `adb connect` |
| `Connection refused` / `No route to host` | 网络调试没开、IP 变了、不在同一网段（含访客网络 AP 隔离） |
| 装完启动闪退 | `adb logcat -d \| grep -i -E "puretv\|AndroidRuntime" \| tail -60`，把原始日志交给用户/开发者判断 |
| 装好后 Home 键仍回原桌面 | 默认桌面没设上（见第 6 节），不是安装失败 |

---

## 9. 你不做的事

- 不 root、不刷机、不开启 sideload 后门服务，不卸载或停用任何系统应用
- 不改开发者选项里的其它开关，只开 ADB 相关的那一项
- 不索取账号、密码、支付信息、授权码；不引导用户付费（装完是 7 天试用，买断由用户在电视里自己决定）
- 不在没有原始输出的情况下宣称「安装成功」
- 不把「请你自己看 IP / 自己挑 APK」丢回给用户

---

## 10. 结束时的总结（5 行内）

```
设备：<品牌 型号>（Android <版本>，<abi>）
连接：<mDNS / 扫描 5555 / 无线调试配对> → <IP:端口>
安装：<文件名>，sha256 校验 <通过>
版本：versionName=<x> versionCode=<y>
桌面：<已设为默认 / 未设，原因>
遗留：<无 / 具体问题>
```
