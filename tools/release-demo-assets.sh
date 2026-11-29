#!/usr/bin/env bash
# 把 README 演示视频传到 demo-assets Release（不走版本号，重复执行会覆盖同名资产）
# 用法：tools/release-demo-assets.sh [mp4 路径]
set -euo pipefail

REPO="WillemLiang/PureTV"
TAG="demo-assets"
ASSET="pure-tv-demo-1080p.mp4"
SRC="${1:-/Users/willem/Dev/AndriodTV/puretv-site/web/public/video/pure-tv-screen-capture-1080p.mp4}"

[ -f "$SRC" ] || { echo "找不到视频：$SRC"; exit 1; }

export HTTPS_PROXY="${HTTPS_PROXY:-http://127.0.0.1:7890}"
export HTTP_PROXY="${HTTP_PROXY:-http://127.0.0.1:7890}"
export NO_PROXY="127.0.0.1,localhost"

TOKEN=$(printf 'protocol=https\nhost=github.com\n\n' | git credential-osxkeychain get | sed -n 's/^password=//p')
[ -n "$TOKEN" ] || { echo "钥匙串里没有 github.com 凭证，先 git push 一次让 git 存下凭据"; exit 1; }

api() { curl -sS --max-time 30 -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" "$@"; }

RID=$(api "https://api.github.com/repos/$REPO/releases/tags/$TAG" | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("id") or "")')

if [ -z "$RID" ]; then
  echo "创建 Release $TAG …"
  RID=$(api -X POST "https://api.github.com/repos/$REPO/releases" \
      -d "{\"tag_name\":\"$TAG\",\"name\":\"demo-assets\",\"body\":\"README 演示视频托管，不参与版本号。\",\"prerelease\":true}" \
      | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("id") or "")')
  [ -n "$RID" ] || { echo "创建 Release 失败"; exit 1; }
fi

EXIST=$(api "https://api.github.com/repos/$REPO/releases/$RID/assets" \
  | python3 -c 'import sys,json;n=sys.argv[1];print(next((a["id"] for a in json.load(sys.stdin) if a["name"]==n),""))' "$ASSET")
if [ -n "$EXIST" ]; then
  echo "已存在同名资产，先删除（${EXIST}）"
  api -X DELETE "https://api.github.com/repos/$REPO/releases/assets/$EXIST" >/dev/null
fi

echo "上传 ${ASSET}（$(du -h "$SRC" | cut -f1)）…"
curl -sS --max-time 300 -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: video/mp4" \
  --data-binary @"$SRC" \
  "https://uploads.github.com/repos/$REPO/releases/$RID/assets?name=$ASSET" \
  | python3 -c 'import sys,json;d=json.load(sys.stdin);print("ok:",d.get("name"),d.get("size"),"bytes",d.get("browser_download_url"))'
