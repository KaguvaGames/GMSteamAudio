// iOS only. Valve's libphonon.a calls two libraries that its release does not contain:
//  - pffft (Fourier transforms): the three functions it uses, on Apple's Accelerate. Lengths are powers of two, as Steam Audio asks for.
//  - libmysofa (custom HRTFs from SOFA files): GMSteamAudio has no function for them, so opening one fails cleanly.
#include <Accelerate/Accelerate.h>
#include <TargetConditionals.h>
#include <cstddef>
#include <vector>

#if TARGET_OS_IPHONE || defined(SA_PFFFT_TEST)

struct PFFFT_Setup
{
    FFTSetup fft = nullptr;
    int n = 0, log2n = 0, kind = 0; // kind: 0 real, 1 complex
};

namespace
{
    // Steam Audio shares a setup between its threads, so the space for the halves belongs to the thread
    DSPSplitComplex scratch(std::size_t n)
    {
        thread_local std::vector<float> space;
        if (space.size() < n * 2) space.resize(n * 2);
        return {space.data(), space.data() + n};
    }
}

extern "C"
{
    PFFFT_Setup* pffft_new_setup(int n, int kind)
    {
        int log2n = 0;
        while ((1 << log2n) < n) ++log2n;
        if (n < 4 || (1 << log2n) != n) return nullptr;
        const FFTSetup fft = vDSP_create_fftsetup(static_cast<vDSP_Length>(log2n), kFFTRadix2);
        if (!fft) return nullptr;
        auto* s = new PFFFT_Setup;
        s->fft = fft; s->n = n; s->log2n = log2n; s->kind = kind;
        return s;
    }

    void pffft_destroy_setup(PFFFT_Setup* s)
    {
        if (!s) return;
        vDSP_destroy_fftsetup(s->fft);
        delete s;
    }

    // direction: 0 forward, 1 backward. Not scaled: backward after forward gives n times the input.
    // Real spectra are (DC, Nyquist), (re 1, im 1), (re 2, im 2)...: how vDSP packs them too
    void pffft_transform_ordered(PFFFT_Setup* s, const float* in, float* out, float*, int direction)
    {
        const vDSP_Length half = static_cast<vDSP_Length>(s->kind == 0 ? s->n / 2 : s->n);
        DSPSplitComplex z = scratch(half);
        vDSP_ctoz(reinterpret_cast<const DSPComplex*>(in), 2, &z, 1, half);
        const FFTDirection way = direction == 0 ? kFFTDirection_Forward : kFFTDirection_Inverse;
        if (s->kind == 0) vDSP_fft_zrip(s->fft, &z, 1, static_cast<vDSP_Length>(s->log2n), way);
        else vDSP_fft_zip(s->fft, &z, 1, static_cast<vDSP_Length>(s->log2n), way);
        vDSP_ztoc(&z, 1, reinterpret_cast<DSPComplex*>(out), 2, half);
        if (s->kind == 0 && direction == 0) // vDSP's real forward transform is twice the mathematical one
        {
            const float by = 0.5f;
            vDSP_vsmul(out, 1, &by, out, 1, static_cast<vDSP_Length>(s->n));
        }
    }

    struct MYSOFA_EASY;
    MYSOFA_EASY* mysofa_open_no_norm(const char*, float, int* length, int* error) { if (length) *length = 0; if (error) *error = 10000; return nullptr; } // MYSOFA_INVALID_FORMAT
    MYSOFA_EASY* mysofa_open_data_no_norm(const char*, long, float, int* length, int* error) { if (length) *length = 0; if (error) *error = 10000; return nullptr; }
    void mysofa_close(MYSOFA_EASY*) {}
    int mysofa_lookup(void*, float*) { return -1; }
    int* mysofa_neighborhood(void*, int) { return nullptr; }
    void mysofa_c2s(float*) {}
    void mysofa_s2c(float*) {}
}

#endif
