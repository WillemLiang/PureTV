# 发版检查清单

顺序固定，不允许跳步。任一环节失败就停下，不带着半成品往下走。

## 1. 版本号

- [ ] `puretv/gradle.properties` 的 `versionName` 改成目标版本
- [ ] `app/build.gradle.kts` 的 `versionCode` **递增 1**（当前仍是 1，这是 1.0.1 的遗留问题，下一版必须修）
- [ ] 官网 `web/public/download/latest/version.txt` 与 `versionName` 一致

## 2. 构建

```bash
cd /Users/willem/Dev/AndriodTV/puretv-site
make r2-apk-all        # 三档构建 + 上传 R2 + apk-check
```

- [ ] `.build/apk/` 下三个文件齐全，大小合理（arm64 ~60 MiB / v7a ~46 MiB / universal ~100 MiB）
- [ ] `make apk-check` 三档 HTTP 200，`content-length` 与本地一致

## 3. 线上校验

```bash
curl -sI https://puretv.online/download/latest/puretv-standard-arm64-v8a.apk | head -5
curl -s  https://puretv.online/download/latest/version.txt
```

- [ ] 三档直链 200
- [ ] `version.txt` 是新版本号
- [ ] 官网下载按钮点击后拿到的是新包（R2 有 300s 缓存，等 5 分钟再复测，或带随机 query 绕过）

## 4. 回填本仓库

- [ ] `cp` 三档 APK 到 `releases/v<版本>/`（universal 超 100 MB，不入库）
- [ ] `shasum -a 256` 生成 `releases/v<版本>/SHA256SUMS.txt`
- [ ] 写 `releases/v<版本>/notes.md`（产物表 + 变更 + 已知问题）
- [ ] 追加 `CHANGELOG.md` 条目（日期用构建日）
- [ ] 更新 `releases.json` 的 `latest`、`updated` 与 `releases` 数组
- [ ] 更新 `README.md` 版本表与校验段里的 SHA-256 前缀

## 5. 打标与推送

```bash
git add -A && git commit -m "release: v<版本>"
git tag v<版本>
git push origin main --tags
```

- [ ] tag 与 `CHANGELOG.md` 条目一致
- [ ] GitHub Releases 建议同步把三档 APK 作为附件挂上（Release 附件单文件上限 2 GB，不受仓库 100 MB 限制）

## 6. 真机冒烟

- [ ] 至少一台真机覆盖安装成功（`adb install -r`）
- [ ] 启动到首页，无闪退
- [ ] 关键路径抽测：媒体库进入、播放页返回键三段式、设置页、手机管理页可达
- [ ] 版本号在 设置 → 应用 → Pure TV 里显示为新版本
