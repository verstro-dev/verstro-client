#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
EXPECTED='/Users/raymond/Projects/Raymond/x-vpn/.worktrees/opt-gov-002-production-baseline/client-app'
if [[ "$ROOT" != "$EXPECTED" || "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
  echo '仅允许在指定工作树的 Apple 芯片 Mac 构建' >&2
  exit 1
fi

cd "$ROOT"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="$ROOT/build/rel002-test/$STAMP"
if [[ -e "$OUT" ]]; then
  echo "输出目录已存在：$OUT" >&2
  exit 1
fi
mkdir -p "$OUT"

# 不调用 setup.dart：它会清理和升级其他构建依赖；只编本工作树的 arm64 核心。
mkdir -p libclash/macos
(
  cd core
  CGO_ENABLED=0 GOOS=darwin GOARCH=arm64 \
    go build -ldflags='-w -s' -tags=with_gvisor \
      -o ../libclash/macos/FlClashCore .
)

flutter build macos --release --no-pub \
  --dart-define=VERSTRO_REL002_TEST_BUILD=true \
  --dart-define=APP_ENV=stable

SOURCE="$ROOT/build/macos/Build/Products/Release/Verstro.app"
APP="$OUT/Verstro-REL002-Test.app"
ZIP="$OUT/Verstro-REL002-Test-arm64.zip"
test -d "$SOURCE"
ditto "$SOURCE" "$APP"

# 只修改构建副本：独立 bundle ID 使偏好、票据、订阅和应用支持目录隔离。
python3 - "$APP/Contents/Info.plist" <<'PY'
import plistlib
import sys

path = sys.argv[1]
with open(path, 'rb') as stream:
    info = plistlib.load(stream)
if info.get('CFBundleIdentifier') != 'com.verstro.app':
    raise SystemExit('原构建的 bundle ID 不符合预期，停止打包')
info['CFBundleIdentifier'] = 'com.verstro.rel002.tuntest'
info['CFBundleName'] = 'Verstro-REL002-Test'
info['CFBundleDisplayName'] = 'Verstro REL-002 Test'
info.pop('CFBundleURLTypes', None)
with open(path, 'wb') as stream:
    plistlib.dump(info, stream)
PY

codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"
python3 - "$APP/Contents/Info.plist" <<'PY'
import plistlib
import sys

with open(sys.argv[1], 'rb') as stream:
    info = plistlib.load(stream)
assert info['CFBundleIdentifier'] == 'com.verstro.rel002.tuntest'
assert info['CFBundleName'] == 'Verstro-REL002-Test'
assert not info.get('CFBundleURLTypes')
print('隔离身份与 URL scheme 检查通过')
PY
file "$APP/Contents/MacOS/Verstro" "$APP/Contents/MacOS/FlClashCore"
lipo -archs "$APP/Contents/MacOS/Verstro" | grep -qw arm64
lipo -archs "$APP/Contents/MacOS/FlClashCore" | grep -qw arm64
ditto -c -k --sequesterRsrc --keepParent "$APP" "$ZIP"
unzip -tq "$ZIP" >/dev/null
shasum -a 256 "$ZIP"
echo "测试包：$ZIP"
