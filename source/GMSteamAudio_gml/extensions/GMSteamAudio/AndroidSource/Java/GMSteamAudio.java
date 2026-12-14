package ${YYAndroidPackageName};

import com.kaguva.steamaudio.SteamAudioFiles;

// The steam_audio_* functions are C++ (GMSteamAudioInternal calls them). This class only gives the C++ side the app's
// included files and its folder.
public final class GMSteamAudio extends GMSteamAudioInternal {
    public GMSteamAudio() {
        SteamAudioFiles.attach(RunnerActivity.CurrentActivity);
    }
}
