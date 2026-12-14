#!/bin/bash
# RtMidi on macOS: builds libGMRtMidi.dylib (CMake), builds the demo with Igor (VM), runs its autotest with the YoYo
# runner and prints autotest_log.txt. Run over SSH on a Mac with GameMaker installed and someone logged in.
#     bash tools/mac/rtm_run_mac.sh [repo folder]
set -u
REPO="${1:-$HOME/Github/GMRtMidi}"
export PATH="$HOME/tools/bin:$PATH"
EXT="$REPO/source/GMRtMidi_gml/extensions/GMRtMidi/source"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
WORK="/tmp/rtmidi_mac"; BIN="$WORK/bin"; OUT="$WORK/out"
rm -rf "$WORK"; mkdir -p "$BIN" "$OUT"

echo "== native build"
( cd "$EXT" && cmake --preset macos-release > "$OUT/cmake.log" 2>&1 && cmake --build --preset macos-release >> "$OUT/cmake.log" 2>&1 ) \
  || { echo "NATIVE BUILD FAILED"; tail -30 "$OUT/cmake.log"; exit 1; }
grep -E "warning|error" "$OUT/cmake.log" | head -20
lipo -info "$EXT/../libGMRtMidi.dylib"

echo "== game build ($(basename "$RT"))"
# Igor writes output/<Project> under the folder it starts in: start it in the project
cd "$REPO/source/GMRtMidi_gml"
"$IGOR" -j=8 "--project=$REPO/source/GMRtMidi_gml/GMRtMidi.yyp" --config=Default "--rp=$RT" "--uf=$UF" "--cache=$WORK/cache" \
    "--temp=$WORK/temp" "--of=$BIN/game.ios" "--tf=$BIN/game.zip" -r=VM -- mac PackageZip > "$OUT/igor.log" 2>&1
# (Igor then signs an .app, which fails over SSH: the keychain is locked. The data file is done by then.)
[ -f "$BIN/assets/game.ios" ] || { echo "COMPILE FAILED"; grep -E "Error|error" "$OUT/igor.log" | head -20; tail -15 "$OUT/igor.log"; exit 1; }
echo "build ok"; ls -la "$BIN/libGMRtMidi.dylib"

SAVE="$HOME/Library/Application Support/com.yoyogames.macyoyorunner"
rm -f "$SAVE"/autotest_*
# the runner reads options.ini and loads the extension from the data file's folder
cp "$BIN/assets/game.ios" "$BIN/game.ios"; DATA="$BIN/game.ios"
echo "== run"
open -n -a "$RT/mac/YoYo Runner.app" --args -game "$DATA" --rtmidi-autotest
sleep 3
SECS=0
while pgrep -f "game $DATA" > /dev/null && [ $SECS -lt 150 ]; do sleep 1; SECS=$((SECS + 1)); done
if pgrep -f "game $DATA" > /dev/null; then pkill -f "game $DATA"; echo "TIMEOUT"; fi
cp "$SAVE"/autotest_* "$OUT"/ 2>/dev/null
if [ -f "$OUT/autotest_log.txt" ]; then cat "$OUT/autotest_log.txt"; else echo "NO AUTOTEST LOG (runner did not start? someone logged in?)"; fi
echo "== output: $OUT"
