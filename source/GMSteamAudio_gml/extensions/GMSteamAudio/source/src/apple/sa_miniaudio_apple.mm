// Apple platforms: miniaudio reaches CoreAudio / AVFoundation through Objective-C, so its implementation is compiled
// here as Objective-C++ (Xcode ignores "-x objective-c++" on a .cpp file).
#include "../native/sa_miniaudio.cpp"
