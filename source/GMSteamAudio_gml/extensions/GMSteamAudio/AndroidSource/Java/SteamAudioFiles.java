package com.kaguva.steamaudio;

import android.content.Context;
import android.content.res.AssetManager;

// Included files are inside the APK, where only Android's AssetManager can read them: hands it to the C++ side
// (src/native/sa_engine.cpp)
public final class SteamAudioFiles {
    private SteamAudioFiles() {}

    public static void attach(Context context) {
        if (context == null) return;
        System.loadLibrary("GMSteamAudio");
        nativeAttach(context.getApplicationContext().getAssets(), context.getFilesDir().getAbsolutePath());
    }

    private static native void nativeAttach(AssetManager assets, String folder);
}
