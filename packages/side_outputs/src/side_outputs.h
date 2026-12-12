#ifndef SIDE_OUTPUTS_H
#define SIDE_OUTPUTS_H

#include <stdint.h>

#if defined(_WIN32)
#define SIDE_EXPORT __declspec(dllexport)
#else
#define SIDE_EXPORT __attribute__((visibility("default"))) __attribute__((used))
#endif

#define SIDE_OUTPUTS 4
#define SIDE_TAPS 64

// Opens an output device, by its name (NULL: the system's default), at a
// sample rate and, for stereo frames, the period asked for. offline opens no
// device: what is routed to it is read with side_output_pull (for tests).
// Returns 0, or miniaudio's error code; 1 when no device has that name.
SIDE_EXPORT int side_output_open(int output, const char *name,
                                 uint32_t sample_rate, uint32_t period,
                                 int offline);

// Closes it; what was routed to it goes back to where it came from.
SIDE_EXPORT void side_output_close(int output);

// 1 while the output plays; 0 once closed, or its device was lost.
SIDE_EXPORT int side_output_alive(int output);

// Sends what passes through a tap to an output, or with -1 leaves it where
// it is.
SIDE_EXPORT void side_tap_route(int tap, int output);

SIDE_EXPORT void side_tap_gain(int tap, float gain);

// What to give side_tap_filter as its user data.
SIDE_EXPORT void *side_tap_data(int tap);

// The audio callback of a filter (flutter_soloud's SoLoudFilterDspCallback_t):
// moves the planar buffer to the tap's output, leaving silence, or leaves it
// alone when the tap is routed nowhere.
SIDE_EXPORT void side_tap_filter(float *buffer, unsigned int samples,
                                 unsigned int buffer_size,
                                 unsigned int channels, float sample_rate,
                                 double time, const float *params,
                                 uint64_t changed, unsigned int param_count,
                                 void *user_data);

// Mixes the next stereo frames of an offline output.
SIDE_EXPORT void side_output_pull(int output, float *out, uint32_t frames);

#endif
