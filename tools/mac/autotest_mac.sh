#!/bin/bash
# GMSteamAudio demo on macOS: builds it with the Mac's Igor (VM) and runs its autotest in the YoYo runner. Run on the
# Mac (over SSH is fine: the runner is started with "open", in the logged-in user's session; someone must be logged in).
#     bash tools/mac/autotest_mac.sh [work dir]
# Igor's mac build stops at code signing over SSH (the keychain is locked), but the game data is made by then.
# The runner's save folder is shared by every YoYo-runner game on the Mac: only autotest_* files are used.
set -u
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmx_steamaudio}"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
BIN="$WORK/bin"; OUT="$WORK/out"
rm -rf "$WORK/cache" "$WORK/temp" "$BIN"; mkdir -p "$BIN" "$OUT"; rm -f "$OUT"/*
echo "runtime: $RT"
cd "$WORK"
"$IGOR" -j=8 "--project=$REPO/source/GMSteamAudio_gml/GMSteamAudio.yyp" --config=Default "--rp=$RT" "--uf=$UF" \
    "--cache=$WORK/cache" "--temp=$WORK/temp" "--of=$BIN/game.ios" "--tf=$BIN/game.zip" -r=VM -- mac PackageZip > "$OUT/igor.log" 2>&1
DATA="$BIN/assets/game.ios"
if [ ! -f "$DATA" ]; then echo "COMPILE FAILED"; grep -E "Error|error" "$OUT/igor.log" | head -30; tail -15 "$OUT/igor.log"; exit 1; fi
if grep -q "Error : gml" "$OUT/igor.log"; then echo "COMPILE ERRORS"; grep "Error : gml" "$OUT/igor.log" | sort -u | head -20; exit 1; fi
echo "build ok"
ls "$BIN" | grep -i dylib | sed 's/^/  bin: /'
# The runner needs the data beside the build's other files (options.ini, the extension's dylibs)
cp "$DATA" "$BIN/game.ios"; DATA="$BIN/game.ios"
SAVE="$HOME/Library/Application Support/com.yoyogames.macyoyorunner"
rm -f "$SAVE"/autotest_*
open -n -a "$RT/mac/YoYo Runner.app" --env GMSA_AUTOTEST=1 --args -game "$DATA"
sleep 3
SECS=0
while pgrep -f "game $DATA" > /dev/null && [ $SECS -lt 1200 ]; do sleep 1; SECS=$((SECS + 1)); done
if pgrep -f "game $DATA" > /dev/null; then pkill -f "game $DATA"; echo "TIMEOUT"; fi
cp "$SAVE"/autotest_* "$OUT/" 2>/dev/null
if [ -f "$OUT/autotest_log.txt" ]; then cat "$OUT/autotest_log.txt"
else echo "NO autotest_log.txt (did the runner start? is someone logged in?)"; fi
if grep -qE 'done ok=(1|true)' "$OUT/autotest_log.txt" 2>/dev/null; then echo "AUTOTEST PASSED"; exit 0; fi
echo "AUTOTEST FAILED"; exit 1
