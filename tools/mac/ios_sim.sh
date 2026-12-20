#!/bin/bash
# Builds the GMSteamAudio demo (made to test itself) for the iOS SIMULATOR and runs its full autotest there.
#     bash tools/mac/ios_sim.sh [work folder]
# Never touches a real device: it creates (or reuses) its own simulator "gmsteamaudio_autotest_sim".
# Steps: Igor "ios Package" (makes the Xcode project;
# signing is not needed) -> xcodebuild for the simulator without signing -> install, launch, read the log.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmsteamaudio_ios}"
SIM_NAME="gmsteamaudio_autotest_sim"
BUNDLE="com.kaguva.gmsteamaudio"
export PATH="$HOME/tools/bin:$PATH"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
OUT="$WORK/out"
rm -rf "$WORK"; mkdir -p "$WORK/proj" "$OUT"

EXT="$ROOT/source/GMSteamAudio_gml/extensions/GMSteamAudio/source"
[ -f "$EXT/../iOSSourceFromMac/GMSteamAudio.zip" ] || { echo "FIRST: cmake preset ios-xcframework-native-release"; exit 1; }

echo "== igor ($(basename "$RT"))"
# build a copy of the project, never the repo folder (Igor writes beside it)
cp -R "$ROOT/source/GMSteamAudio_gml/." "$WORK/proj/"
rm -rf "$WORK/proj/extensions/GMSteamAudio/source/out"
sed -i '' 's/environment_get_variable("GMSA_AUTOTEST") != ""/true/' "$WORK/proj/objects/obj_sa_demo_app/Create_0.gml"
(cd "$WORK" && "$IGOR" -j=8 "--project=$WORK/proj/GMSteamAudio.yyp" --config=Default "--rp=$RT" "--uf=$UF" \
    "--cache=$WORK/cache" "--temp=$WORK/temp" "--of=$WORK/bin/game.ios" "--tf=$WORK/bin/GMSteamAudio.ipa" -r=VM -- ios Package \
    > "$OUT/igor.log" 2>&1)
XP="$WORK/bin/GMSteamAudio"
[ -d "$XP/GMSteamAudio.xcodeproj" ] || { echo "IGOR MADE NO XCODE PROJECT"; grep -iE "error" "$OUT/igor.log" | head -20; exit 1; }
# Igor leaves Fw/ empty when it runs on the Mac itself (the IDE unzips the framework when it builds remotely)
for z in GMSteamAudio phonon; do unzip -q -o "$WORK/proj/extensions/GMSteamAudio/iOSSourceFromMac/$z.zip" -d "$XP/Fw"; done

echo "== Steam Audio for the simulator"
# Valve's iOS library is for real devices only. The simulator of an Apple silicon Mac runs the same arm64 code, so this
# test (and only it: nothing of this is shipped) marks a copy of the library as made for the simulator.
PH=$(find "$XP/Fw/phonon.xcframework" -name "*.a" | head -1); S="$WORK/simlib"; rm -rf "$S"; mkdir -p "$S/o" "$S/dev"
lipo -thin arm64 "$PH" -output "$S/dev/libphonon.a" 2>/dev/null || cp "$PH" "$S/dev/libphonon.a"
perl -e '
# every object of the archive, also those with the same name
my ($s) = @ARGV; open(F, "<:raw", "$s/dev/libphonon.a") or die; local $/; my $d = <F>; my ($p, $n) = (8, 0);
while ($p + 60 <= length $d) { my $h = substr($d, $p, 60); my $name = substr($h, 0, 16); my $size = substr($h, 48, 10) + 0; my $b = substr($d, $p + 60, $size); $p += 60 + $size + ($size & 1);
  if ($name =~ m{^#1/(\d+)}) { $name = substr($b, 0, $1); $b = substr($b, $1); $name =~ s/\0.*//s; }
  next if $name =~ /SYMDEF/; open(O, ">:raw", sprintf("$s/o/%04d.o", $n++)); print O $b; close O; }' "$S"
perl -e '
# in place, because the objects have no room for a longer command: LC_BUILD_VERSION gets the simulator as its platform;
# the older LC_VERSION_MIN_IPHONEOS (always a device) becomes LC_SOURCE_VERSION of the same size, which says nothing
my %n; for my $f (@ARGV) { open(F, "<:raw", $f) or die; local $/; my $d = <F>; close F; next unless unpack("V", $d) == 0xfeedfacf;
  my ($p, $c) = (32, unpack("V", substr($d, 16, 4))); for (1 .. $c) { my ($cmd, $size) = unpack("VV", substr($d, $p, 8));
    if ($cmd == 0x32) { substr($d, $p + 8, 4) = pack("V", 7); $n{build}++ } elsif ($cmd == 0x25) { substr($d, $p, 4) = pack("V", 0x2a); substr($d, $p + 8, 8) = "\0" x 8; $n{old}++ } $p += $size; }
  open(O, ">:raw", $f); print O $d; close O; } print "objects marked: ", join(", ", map { "$_ $n{$_}" } sort keys %n), " of ", scalar(@ARGV), "\n";' "$S"/o/*.o
mkdir -p "$S/sim"; libtool -static -o "$S/sim/libphonon.a" "$S"/o/*.o 2>> "$OUT/simlib.log"
# the framework described by hand: Apple's tool wants to read a platform from the objects
HD=$(find "$XP/Fw/phonon.xcframework" -type d -name Headers | head -1); [ -n "$HD" ] && cp -R "$HD" "$S/Headers"
FW="$XP/Fw/phonon.xcframework"; rm -rf "$FW"; mkdir -p "$FW/ios-arm64-simulator"; cp "$S/sim/libphonon.a" "$FW/ios-arm64-simulator/"
HP=""; [ -d "$S/Headers" ] && cp -R "$S/Headers" "$FW/ios-arm64-simulator/Headers" && HP="<key>HeadersPath</key><string>Headers</string>"
cat > "$FW/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>AvailableLibraries</key><array><dict>
<key>LibraryIdentifier</key><string>ios-arm64-simulator</string><key>LibraryPath</key><string>libphonon.a</string>$HP
<key>SupportedArchitectures</key><array><string>arm64</string></array>
<key>SupportedPlatform</key><string>ios</string><key>SupportedPlatformVariant</key><string>simulator</string>
</dict></array>
<key>CFBundlePackageType</key><string>XFWK</string><key>XCFrameworkFormatVersion</key><string>1.0</string>
</dict></plist>
PLIST

echo "== xcodebuild (simulator, no signing)"
# Xcode 27 builds the simulator from iOS 15; the game's own minimum (options_ios) is 15.0 too
(cd "$XP" && xcodebuild -project GMSteamAudio.xcodeproj -scheme GMSteamAudio -configuration Release -sdk iphonesimulator \
    -destination "generic/platform=iOS Simulator" -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO \
    IPHONEOS_DEPLOYMENT_TARGET=15.0 ARCHS=arm64 ONLY_ACTIVE_ARCH=NO build > "$OUT/xcodebuild.log" 2>&1)
APP="$WORK/dd/Build/Products/Release-iphonesimulator/GMSteamAudio.app"
if ! grep -q "BUILD SUCCEEDED" "$OUT/xcodebuild.log"; then
    echo "XCODEBUILD FAILED"; grep -E "error:|Undefined symbols|referenced from" "$OUT/xcodebuild.log" | sort -u | head -30; exit 1
fi
echo "build ok"

# An app linked with the iOS 27 SDK must use UIKit scenes, and GameMaker 2024.14's does not: iOS 27 stops it at start.
# For this simulator test only, mark the program as linked with the iOS 18 SDK and sign it again (ad hoc).
vtool -set-build-version 7 15.0 18.0 -replace -output "$APP/GMSteamAudio.tmp" "$APP/GMSteamAudio" 2>> "$OUT/xcodebuild.log" && mv "$APP/GMSteamAudio.tmp" "$APP/GMSteamAudio"
codesign -f -s - --deep "$APP" 2>> "$OUT/xcodebuild.log"

echo "== simulator"
UDID=$(xcrun simctl list devices | grep " $SIM_NAME (" | head -1 | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/')
if [ -z "$UDID" ]; then
    RUNTIME=$(xcrun simctl list runtimes | grep -E "^iOS " | grep -v unavailable | tail -1 | sed -E 's/.* - (com\.apple\.[^ ]+).*/\1/')
    # a current model: the list is sorted by name, so "iPhone 7" would come last and the newest runtime refuses it
    TYPE=$(xcrun simctl list devicetypes | grep -E "^iPhone 17 \(" | head -1 | sed -E 's/.*\((com\.apple\.[^)]+)\).*/\1/')
    [ -n "$TYPE" ] || TYPE=$(xcrun simctl list devicetypes | grep -E "^iPhone 1[5-9] \(" | tail -1 | sed -E 's/.*\((com\.apple\.[^)]+)\).*/\1/')
    UDID=$(xcrun simctl create "$SIM_NAME" "$TYPE" "$RUNTIME")
    echo "created $SIM_NAME $UDID ($TYPE, $RUNTIME)"
fi
xcrun simctl boot "$UDID" 2>/dev/null
xcrun simctl bootstatus "$UDID" -b > /dev/null 2>&1
xcrun simctl uninstall "$UDID" "$BUNDLE" 2>/dev/null
xcrun simctl install "$UDID" "$APP" || { echo "INSTALL FAILED"; exit 1; }
xcrun simctl launch --console-pty "$UDID" "$BUNDLE" > "$OUT/console.log" 2>&1 &
LPID=$!

echo "== waiting for the autotest"
DATA=""
SECS=0
while [ $SECS -lt 1500 ]; do
    sleep 2; SECS=$((SECS + 2))
    [ -z "$DATA" ] && DATA=$(xcrun simctl get_app_container "$UDID" "$BUNDLE" data 2>/dev/null)
    LOG=$( [ -n "$DATA" ] && find "$DATA" -name "autotest_log.txt" 2>/dev/null | head -1)
    if [ -n "$LOG" ] && grep -q "RESULT=" "$LOG"; then break; fi
done
xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null
kill $LPID 2>/dev/null
if [ -n "${LOG:-}" ]; then cp "$(dirname "$LOG")"/autotest_*.* "$LOG" "$OUT/" 2>/dev/null; cat "$LOG"; else echo "NO autotest_log.txt after ${SECS}s"; grep -iE "error|exception|crash" "$OUT/console.log" | head -20; fi
xcrun simctl shutdown "$UDID" 2>/dev/null
echo "output: $OUT"
