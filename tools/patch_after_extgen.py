"""Changes to extgen's output that have to be made again after every run (tools/extgen.sh calls this)."""
import pathlib, re, subprocess
R = pathlib.Path(__file__).resolve().parents[1]
G = R / 'source/GMSteamAudio_gml'
E = G / 'extensions/GMSteamAudio/source'


def write(p, t): p.write_text(t, encoding='utf-8', newline='\n')


# 1. iOS: a minimum version (extgen sets none, so the library would say the SDK's newest)
p = E / 'cmake/apple_mobile/extgen_xcframework_package.cmake'
t = p.read_text(encoding='utf-8')
if 'CMAKE_OSX_DEPLOYMENT_TARGET=15.0' not in t:
    t, n = re.subn(r'(-DCMAKE_OSX_SYSROOT=\S+)', r'\1 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0', t)
    if not n: raise SystemExit('extgen changed the iOS packaging')
    write(p, t)
    print('iOS minimum version:', n, 'places')

# 2. ExtensionCore: callbacks on HTML5. The same version as in the other Kaguva Games extensions, so they share one copy in a project
subprocess.run(['perl', str(R / 'tools/patch_extcore_web.pl'), str(G / 'scripts/ExtensionCore_api/ExtensionCore_api.gml')], check=True)

# 3. Library missing or blocked: GameMaker's external functions then return 0 and leave the return buffer as it was, so
#    steam_audio_init gave leftover data. Every wrapper asks the library first; init and last_error say what is wrong.
p = G / 'scripts/GMSteamAudio_API/GMSteamAudio_API.gml'
t = p.read_text(encoding='utf-8')
if '__GMSteamAudio_library_ok' not in t:
    old = '''    static __available__ = extension_exists("GMSteamAudio");
    return __available__;
}'''
    if t.count(old) != 1: raise SystemExit('extgen changed __GMSteamAudio_is_available')
    t = t.replace(old, '''    static __available__ = extension_exists("GMSteamAudio") && __GMSteamAudio_library_ok();
    return __available__;
}

/// @desc tools/patch_after_extgen.py: false when the library file is missing or was blocked (its functions then return 0)
/// @ignore
function __GMSteamAudio_library_ok()
{
    static __ok__ = (__steam_audio_check_library() == 4801);
    return __ok__;
}''')
    head = re.search(r'function steam_audio_init\(_settings\)\s*\{\s*var __available__ = __GMSteamAudio_is_available\(\);\s*if \(!__available__\) return;', t)
    if not head: raise SystemExit('extgen changed steam_audio_init')
    t = t[:head.start()] + head.group(0)[:-len('if (!__available__) return;')] + \
        'if (!__available__) return extension_exists("GMSteamAudio") ? SteamAudioError.LibraryMissing : undefined;' + t[head.end():]
    write(p, t)
    print('library check: patched')
