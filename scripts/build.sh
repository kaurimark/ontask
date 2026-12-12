#!/bin/sh
# Build OnTask.app. With "install": copy it to /Applications and start it.
set -eu
cd "$(dirname "$0")/.."
swift build -c release
APP=build/OnTask.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/OnTask "$APP/Contents/MacOS/OnTask"
cp Info.plist "$APP/Contents/Info.plist"
mkdir -p "$APP/Contents/Resources"
cp Resources/* "$APP/Contents/Resources/"
codesign --force --sign - "$APP"
if [ "${1:-}" = install ]; then
    pkill -x OnTask || true
    rm -rf /Applications/OnTask.app
    cp -R "$APP" /Applications/
    open /Applications/OnTask.app
    echo "Installed /Applications/OnTask.app"
else
    echo "Built $APP"
fi
