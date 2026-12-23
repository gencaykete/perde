#!/bin/sh
# Builds build/Perde.app. Needs only the Xcode Command Line Tools.
# With --release, builds for Apple silicon and Intel and zips the result into build/release.
set -e
cd "$(dirname "$0")/.."
version=0.1.0
if [ "$1" = --release ]; then
  app=build/release/Perde.app
  for arch in arm64 x86_64; do
    swift build -c release --triple "$arch-apple-macosx14.0" --scratch-path ".build/$arch"
  done
else
  app=build/Perde.app
  swift build -c release
fi
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
if [ "$1" = --release ]; then
  lipo -create .build/arm64/release/Perde .build/x86_64/release/Perde -output "$app/Contents/MacOS/Perde"
else
  cp .build/release/Perde "$app/Contents/MacOS/"
fi
cp Resources/Perde.icns "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.gencaykete.perde</string>
<key>CFBundleName</key><string>Perde</string>
<key>CFBundleExecutable</key><string>Perde</string>
<key>CFBundleIconFile</key><string>Perde</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleLocalizations</key><array><string>en</string><string>tr</string></array>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force --sign - "$app"
echo "$PWD/$app"
if [ "$1" = --release ]; then
  zip="build/release/Perde-$version.zip"
  rm -f "$zip"
  ditto -c -k --keepParent "$app" "$zip"
  shasum -a 256 "$zip"
fi
