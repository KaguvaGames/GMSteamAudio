#!/bin/bash
# Makes the film of the house on the Mac, after autotest_mac.sh has built the demo: pictures (show/0000.png...) and what the fox hears
# (show/sound.f32: stereo, 32-bit float, 48000 Hz) in the runner's save folder. Nothing is played.
D="${1:-/tmp/gmx_steamaudio}/bin/game.ios"; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
S="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/show"; rm -rf "$S"; L=/tmp/gmsa_show.log; rm -f $L
open -n -a "$RT/mac/YoYo Runner.app" --env GMSA_SHOW=1 --stdout $L --stderr $L --args -game "$D"
sleep 5; for i in $(seq 1500); do pgrep -f "game $D" >/dev/null || break; sleep 1; done
pkill -f "game $D"; grep -A6 "ERROR" $L | head -20; grep "failed" $L | head; ls "$S" | wc -l; echo "film done"
