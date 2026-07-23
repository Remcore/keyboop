#!/bin/bash
# Intel (x86_64) сборка Keyboop.app через swiftc, БЕЗ FluidAudio (Parakeet) и БЕЗ Sparkle.
# Голос — через whisper.cpp (собран под x86_64). Ad-hoc подпись, для локального запуска.
set -e
cd "$(dirname "$0")"

APP="Keyboop.app"
echo "▸ swiftc compile (x86_64)…"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

WHISPER="vendor/whisper.cpp"
if [ ! -f "$WHISPER/build/src/libwhisper.a" ]; then
  echo "⚠️  whisper.cpp не собран под x86_64. Собери:"
  echo "    cd $WHISPER && cmake -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF \\"
  echo "      -DCMAKE_OSX_ARCHITECTURES=x86_64 -DWHISPER_BUILD_EXAMPLES=OFF -DWHISPER_BUILD_TESTS=OFF \\"
  echo "      -DWHISPER_BUILD_SERVER=OFF && cmake --build build -j"
  exit 1
fi

swiftc -O Sources/Keyboop/*.swift \
  -o "$APP/Contents/MacOS/Keyboop" \
  -swift-version 5 -target x86_64-apple-macos14.0 \
  -import-objc-header Sources/Keyboop/whisper-bridging.h \
  -I "$WHISPER/include" -I "$WHISPER/ggml/include" \
  -L "$WHISPER/build/src" -L "$WHISPER/build/ggml/src" \
  -L "$WHISPER/build/ggml/src/ggml-metal" -L "$WHISPER/build/ggml/src/ggml-blas" \
  -lwhisper -lggml -lggml-cpu -lggml-metal -lggml-blas -lggml-base -lc++ \
  -framework AppKit -framework Carbon -framework ServiceManagement -framework ApplicationServices \
  -framework AVFoundation -framework CoreAudio -framework AudioToolbox -framework Metal -framework MetalKit -framework Accelerate -framework CoreML \
  -framework SwiftUI -Xlinker -weak_framework -Xlinker Translation

cp Sources/Keyboop/Resources/*.json "$APP/Contents/Resources/" 2>/dev/null || echo "  (нет Resources/*.json — детектор будет без данных)"
cp Sources/Keyboop/Resources/keyboop-logo-anim.mp4 "$APP/Contents/Resources/" 2>/dev/null \
  && echo "  ресурс: keyboop-logo-anim.mp4 (онбординг)" || true

if [ -d Resources/Assets.xcassets ]; then
  actool Resources/Assets.xcassets --compile "$APP/Contents/Resources" \
    --platform macosx --minimum-deployment-target 14.0 \
    --output-partial-info-plist /tmp/keyboop-assets-plist.plist >/dev/null 2>&1 \
    && echo "  ассеты: AccentColor скомпилирован" || echo "  ассеты: actool не справился"
fi

cp Resources/AppIcon.icns "$APP/Contents/Resources/" 2>/dev/null \
  && echo "  иконка: AppIcon.icns" || true

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>            <string>Keyboop</string>
    <key>CFBundleDisplayName</key>     <string>Keyboop</string>
    <key>CFBundleIdentifier</key>      <string>ru.keyboop.app.intel</string>
    <key>CFBundleVersion</key>         <string>0.2.12</string>
    <key>CFBundleShortVersionString</key> <string>0.2.12</string>
    <key>CFBundleExecutable</key>      <string>Keyboop</string>
    <key>CFBundleIconFile</key>        <string>AppIcon</string>
    <key>CFBundlePackageType</key>     <string>APPL</string>
    <key>LSMinimumSystemVersion</key>  <string>14.0</string>
    <key>LSUIElement</key>             <true/>
    <key>NSAccentColorName</key>       <string>AccentColor</string>
    <key>NSMicrophoneUsageDescription</key> <string>Keyboop распознаёт надиктованный текст локально, на вашем Mac. Аудио никуда не отправляется.</string>
    <key>NSPrincipalClass</key>        <string>NSApplication</string>
    <key>NSHumanReadableCopyright</key><string>Keyboop — free &amp; open source</string>
</dict>
</plist>
PLIST

# Ad-hoc подпись с dev-entitlements (без Library Validation — на всякий случай для CoreML/Metal).
codesign --force --sign - --entitlements Keyboop-dev.entitlements "$APP" >/dev/null 2>&1 \
  && echo "  подпись: ad-hoc + entitlements" \
  || echo "  ⚠️  подпись не удалась"

echo "✓ Готово: $APP (x86_64, whisper-only, без Sparkle)"
echo "  Запуск:  open \"$APP\""
