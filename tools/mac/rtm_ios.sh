#!/bin/bash
# Builds GMRtMidi.xcframework and the demo for the iOS SIMULATOR (no signing) and runs the autotest there. On a Mac with Xcode and GameMaker.
#     bash tools/mac/rtm_ios.sh build            xcframework, Igor, xcodebuild
#     bash tools/mac/rtm_ios.sh run [noaudio]    the autotest; noaudio: without the audio background mode (virtual ports refused)
# Never touches a real device. Work folder: /tmp/rtmidi_ios
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; N=GMRtMidi; BUNDLE=com.kaguva.gmrtmidi; WORK=/tmp/rtmidi_ios; OUT="$WORK/out"
APP="$WORK/dd/Build/Products/Release-iphonesimulator/$N.app"
export PATH="$HOME/tools/bin:$PATH"

if [ "${1:-}" = build ]; then
    RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
    UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
    rm -rf "$WORK"; mkdir -p "$WORK/proj" "$OUT"
    EXT="$ROOT/source/${N}_gml/extensions/$N/source"; PS=ios-xcframework-native-release
    perl "$ROOT/tools/patch_ios_min.pl" "$EXT/cmake/apple_mobile/extgen_xcframework_package.cmake" || exit 1
    rm -rf "$EXT/out/_xcbuild_ios" "$EXT/out/build/$PS"
    (cd "$EXT" && cmake --preset $PS && cmake --build out/build/$PS --config Release --target package_ios_xcframework) > "$OUT/cmake.log" 2>&1 \
        || { echo "XCFRAMEWORK FAILED"; grep error "$OUT/cmake.log" | head -20; exit 1; }
    echo "xcframework ok"; grep "warning:" "$OUT/cmake.log" | sort -u | head
    # a copy of the project: Igor writes beside it
    cp -R "$ROOT/source/${N}_gml/." "$WORK/proj/"; rm -rf "$WORK/proj/extensions/$N/source/out"
    (cd "$WORK" && "$RT/bin/igor/osx/arm64/Igor" -j=8 "--project=$WORK/proj/$N.yyp" --config=Default "--rp=$RT" "--uf=$UF" "--cache=$WORK/cache" \
        "--temp=$WORK/temp" "--of=$WORK/bin/game.ios" "--tf=$WORK/bin/$N.ipa" -r=VM -- ios Package > "$OUT/igor.log" 2>&1)
    XP="$WORK/bin/$N"; [ -d "$XP/$N.xcodeproj" ] || { echo "NO XCODE PROJECT"; grep -i error "$OUT/igor.log" | head -20; exit 1; }
    unzip -q -o "$WORK/proj/extensions/$N/iOSSourceFromMac/$N.zip" -d "$XP/Fw"     # Igor leaves Fw empty when it runs on the Mac itself
    (cd "$XP" && xcodebuild -project $N.xcodeproj -scheme $N -configuration Release -sdk iphonesimulator -destination "generic/platform=iOS Simulator" \
        -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO IPHONEOS_DEPLOYMENT_TARGET=15.0 ARCHS=arm64 build > "$OUT/xcodebuild.log" 2>&1)
    grep -q "BUILD SUCCEEDED" "$OUT/xcodebuild.log" || { echo "XCODEBUILD FAILED"; grep -E "error:|Undefined|referenced from" "$OUT/xcodebuild.log" | sort -u | head -20; exit 1; }
    # GameMaker 2024.14 has no UIScene support and iOS 27 stops such apps when linked with its SDK: test builds say SDK 18 (platform 7 = simulator)
    vtool -set-build-version 7 15.0 18.0 -replace -output "$APP/$N.t" "$APP/$N" 2>/dev/null && mv "$APP/$N.t" "$APP/$N" && chmod +x "$APP/$N"
    /usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" -c "Print :UIBackgroundModes" "$APP/Info.plist"
    echo "APP OK, rtmidi functions: $(nm "$APP/$N" | grep -c "__EXT_NATIVE__rtmidi")"; exit 0
fi

[ -d "$APP" ] || { echo "NO APP: build first"; exit 1; }
V="$WORK/run_${2:-audio}"; rm -rf "$V"; mkdir -p "$V"; cp -R "$APP" "$V/"; A="$V/$N.app"
[ "${2:-}" = noaudio ] && /usr/libexec/PlistBuddy -c "Delete :UIBackgroundModes" "$A/Info.plist"
codesign -f -s - --deep "$A" 2>/dev/null
SIM=gmrtmidi_autotest_sim
udid() { xcrun simctl list devices | grep " $SIM (" | head -1 | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/'; }
U=$(udid)
if [ -z "$U" ]; then
    RTM=$(xcrun simctl list runtimes | grep -E "^iOS " | grep -v unavailable | tail -1 | sed -E 's/.* - (com\.apple\.[^ ]+).*/\1/')
    U=$(xcrun simctl create $SIM com.apple.CoreSimulator.SimDeviceType.iPhone-17 "$RTM") || exit 1
fi
xcrun simctl boot "$U" 2>/dev/null; xcrun simctl bootstatus "$U" -b > /dev/null 2>&1
xcrun simctl uninstall "$U" $BUNDLE 2>/dev/null
xcrun simctl install "$U" "$A" || { echo "INSTALL FAILED"; xcrun simctl shutdown "$U"; exit 1; }
SIMCTL_CHILD_RTMIDI_AUTOTEST=1 xcrun simctl launch --console-pty "$U" $BUNDLE > "$V/console.log" 2>&1 & P=$!
S=0; LOG=""
while [ $S -lt 400 ]; do sleep 2; S=$((S + 2))
    D=$(xcrun simctl get_app_container "$U" $BUNDLE data 2>/dev/null); [ -n "$D" ] && LOG=$(find "$D" -name autotest_log.txt | head -1)
    [ -n "$LOG" ] && grep -q "^done" "$LOG" && break
done
if [ -n "$LOG" ]; then cp "$(dirname "$LOG")"/autotest_* "$V/"; cat "$LOG"; else echo "NO LOG after ${S}s"; tail -30 "$V/console.log"; fi
xcrun simctl terminate "$U" $BUNDLE 2>/dev/null; kill $P 2>/dev/null; xcrun simctl shutdown "$U" 2>/dev/null
echo "== output: $V"
