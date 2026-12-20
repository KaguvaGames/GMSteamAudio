#!/bin/bash
# Regenerates the glue code after a change of spec.gmidl: extgen runs on a Mac, its output comes back here.
# Usage: bash tools/extgen.sh <ssh name of the Mac with ~/tools/extgen>
set -eu
cd "$(dirname "$0")/.."
M=${1:?ssh name of the Mac}
G=source/GMSteamAudio_gml; E=$G/extensions/GMSteamAudio; W=gmx/gmsteamaudio_gen
tar cf - --exclude=out --exclude=third_party --exclude=src --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' $E $G/scripts $G/extensions/ExtensionCore \
  | ssh -o BatchMode=yes "$M" "mkdir -p ~/$W/docs && cd ~/$W && rm -rf source && tar xf - && cd $E/source && mkdir -p src third_party && ~/tools/extgen/extgen --config config.json 2>&1 | tail -15 >&2 \
    && cd ~/$W && tar cf - docs/extgen_docs.js $G/scripts/GMSteamAudio_API $G/scripts/ExtensionCore_api $G/extensions/ExtensionCore $E/GMSteamAudio.yy $E/injections \
    $E/AndroidSource/Java/code_gen $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt $E/source/CMakePresets.json $E/source/extgen.schema.json $E/source/config.json $E/source/templates && rm -rf ~/$W" | tar xf -
python tools/patch_after_extgen.py
