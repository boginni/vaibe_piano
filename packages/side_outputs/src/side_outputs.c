#define MA_API static
#define MA_NO_DECODING
#define MA_NO_ENCODING
#define MA_NO_GENERATION
#define MA_NO_RESOURCE_MANAGER
#define MA_NO_NODE_GRAPH
#define MA_NO_ENGINE
#define MINIAUDIO_IMPLEMENTATION
#include "miniaudio/miniaudio.h"

#include "side_outputs.h"

#include <string.h>

// Two devices have two clocks. Each tap is a ring one thread writes (the
// engine's mix) and one reads (the side device's callback), read a hair
// faster or slower to keep it about as full as it should be, so neither runs
// dry nor falls behind.
#define RING 16384
#define MASK (RING - 1)
#define MAX_PULL 0.005

typedef struct {
  ma_int32 output;   // atomic; -1 for nowhere
  ma_int32 reading;  // atomic; a callback is in it
  ma_int32 fresh;    // atomic; routed since it was last read
  ma_uint32 gain;    // atomic; the bits of a float
  ma_uint32 block;   // atomic; frames the engine writes at once
  ma_uint32 written; // atomic; frames, running over
  ma_uint32 taken;   // atomic; frames, running over
  // The reader's own.
  ma_bool32 primed;
  double fraction;
  double level;
  float frames[RING][2];
} tap_t;

typedef struct {
  ma_int32 alive; // atomic
  ma_bool32 offline;
  ma_bool32 has_context;
  ma_bool32 has_device;
  ma_uint32 largest;
  ma_context context;
  ma_device device;
} output_t;

static tap_t taps[SIDE_TAPS];
static output_t outputs[SIDE_OUTPUTS];

static ma_int32 load(const ma_int32 *value) {
  return ma_atomic_load_i32(value);
}

static ma_uint32 load_u(const ma_uint32 *value) {
  return ma_atomic_load_32(value);
}

static float load_gain(const tap_t *tap) {
  ma_uint32 bits = load_u(&tap->gain);
  float gain;
  memcpy(&gain, &bits, sizeof(gain));
  return gain;
}

// As flutter_soloud's engine does (it starts SoLoud without its rounding
// curve), so it is as loud on either device.
static float clip(float x) {
  return x < -1.0f ? -1.0f : x > 1.0f ? 1.0f : x;
}

static float between(float a, float b, float c, float d, float t) {
  const float c1 = 0.5f * (c - a);
  const float c2 = a - 2.5f * b + 2.0f * c - 0.5f * d;
  const float c3 = 0.5f * (d - a) + 1.5f * (b - c);
  return ((c3 * t + c2) * t + c1) * t + b;
}

static void mix_tap(tap_t *tap, output_t *output, float *out, ma_uint32 count) {
  const ma_uint32 written = load_u(&tap->written);
  if (ma_atomic_exchange_i32(&tap->fresh, 0) != 0) {
    ma_atomic_exchange_32(&tap->taken, written);
    tap->primed = MA_FALSE;
  }
  ma_uint32 taken = load_u(&tap->taken);
  const ma_uint32 fill = written - taken;
  const ma_uint32 wanted = output->largest + load_u(&tap->block) + 128;
  if (!tap->primed) {
    if (fill < wanted) {
      return;
    }
    tap->primed = MA_TRUE;
    tap->fraction = 0;
    tap->level = fill;
  }
  tap->level += ((double)fill - tap->level) * 0.005;
  double pull = (tap->level - wanted) / 88200.0;
  if (pull > MAX_PULL) pull = MAX_PULL;
  if (pull < -MAX_PULL) pull = -MAX_PULL;
  const double step = 1.0 + pull;
  const float gain = load_gain(tap);
  double at = tap->fraction;
  for (ma_uint32 i = 0; i < count; i++) {
    const ma_uint32 whole = (ma_uint32)at;
    if (whole + 3 > fill) {
      // Ran dry: the engine went idle, or stalled. Start again once there is
      // enough to go on with.
      tap->primed = MA_FALSE;
      break;
    }
    const float t = (float)(at - whole);
    const ma_uint32 from = taken + whole;
    for (int c = 0; c < 2; c++) {
      out[i * 2 + c] +=
          gain * between(tap->frames[(from - 1) & MASK][c],
                         tap->frames[from & MASK][c],
                         tap->frames[(from + 1) & MASK][c],
                         tap->frames[(from + 2) & MASK][c], t);
    }
    at += step;
  }
  if (!tap->primed) {
    ma_atomic_exchange_32(&tap->taken, written);
    return;
  }
  const ma_uint32 whole = (ma_uint32)at;
  tap->fraction = at - whole;
  ma_atomic_exchange_32(&tap->taken, taken + whole);
}

static void mix(int index, float *out, ma_uint32 count) {
  output_t *output = &outputs[index];
  memset(out, 0, sizeof(float) * 2 * count);
  if (count > output->largest) {
    output->largest = count;
  }
  for (int i = 0; i < SIDE_TAPS; i++) {
    tap_t *tap = &taps[i];
    ma_atomic_exchange_i32(&tap->reading, 1);
    if (load(&tap->output) == index + 1) {
      mix_tap(tap, output, out, count);
    }
    ma_atomic_exchange_i32(&tap->reading, 0);
  }
  for (ma_uint32 i = 0; i < count * 2; i++) {
    out[i] = clip(out[i]);
  }
}

static void on_data(ma_device *device, void *out, const void *in,
                    ma_uint32 count) {
  (void)in;
  mix((int)(intptr_t)device->pUserData, (float *)out, count);
}

static void on_notification(const ma_device_notification *notification) {
  if (notification->type == ma_device_notification_type_stopped) {
    const int index = (int)(intptr_t)notification->pDevice->pUserData;
    ma_atomic_exchange_i32(&outputs[index].alive, 0);
  }
}

static int valid(int index, int count) { return index >= 0 && index < count; }

int side_output_open(int index, const char *name, uint32_t sample_rate,
                     uint32_t period, int offline) {
  if (!valid(index, SIDE_OUTPUTS)) {
    return MA_INVALID_ARGS;
  }
  side_output_close(index);
  output_t *output = &outputs[index];
  output->largest = period;
  output->offline = offline != 0;
  if (offline) {
    ma_atomic_exchange_i32(&output->alive, 1);
    return 0;
  }

  // PulseAudio first, as flutter_soloud does: it names the same devices.
  const ma_backend backends[] = {ma_backend_wasapi,     ma_backend_coreaudio,
                                 ma_backend_pulseaudio, ma_backend_alsa,
                                 ma_backend_jack};
  ma_context_config context = ma_context_config_init();
  ma_result result = ma_context_init(
      backends, sizeof(backends) / sizeof(backends[0]), &context,
      &output->context);
  if (result != MA_SUCCESS) {
    return result;
  }
  output->has_context = MA_TRUE;

  ma_device_id id;
  ma_bool32 found = name == NULL;
  if (name != NULL) {
    ma_device_info *infos;
    ma_uint32 count;
    result = ma_context_get_devices(&output->context, &infos, &count, NULL,
                                    NULL);
    for (ma_uint32 i = 0; result == MA_SUCCESS && i < count; i++) {
      if (strcmp(infos[i].name, name) == 0) {
        id = infos[i].id;
        found = MA_TRUE;
        break;
      }
    }
  }
  if (!found) {
    side_output_close(index);
    return result == MA_SUCCESS ? 1 : result;
  }

  ma_device_config config = ma_device_config_init(ma_device_type_playback);
  config.playback.pDeviceID = name == NULL ? NULL : &id;
  config.playback.format = ma_format_f32;
  config.playback.channels = 2;
  config.sampleRate = sample_rate;
  config.periodSizeInFrames = period;
  config.noPreSilencedOutputBuffer = MA_TRUE;
  config.noClip = MA_TRUE;
  config.dataCallback = on_data;
  config.notificationCallback = on_notification;
  config.pUserData = (void *)(intptr_t)index;
  result = ma_device_init(&output->context, &config, &output->device);
  if (result == MA_SUCCESS) {
    output->has_device = MA_TRUE;
    result = ma_device_start(&output->device);
  }
  if (result != MA_SUCCESS) {
    side_output_close(index);
    return result;
  }
  ma_atomic_exchange_i32(&output->alive, 1);
  return 0;
}

void side_output_close(int index) {
  if (!valid(index, SIDE_OUTPUTS)) {
    return;
  }
  output_t *output = &outputs[index];
  ma_atomic_exchange_i32(&output->alive, 0);
  if (output->has_device) {
    ma_device_uninit(&output->device);
    output->has_device = MA_FALSE;
  }
  if (output->has_context) {
    ma_context_uninit(&output->context);
    output->has_context = MA_FALSE;
  }
  output->offline = MA_FALSE;
}

int side_output_alive(int index) {
  return valid(index, SIDE_OUTPUTS) ? load(&outputs[index].alive) : 0;
}

// Outputs are kept one up, so that a tap at rest (all zeros) goes nowhere.
void side_tap_route(int index, int output) {
  if (!valid(index, SIDE_TAPS)) {
    return;
  }
  tap_t *tap = &taps[index];
  const ma_int32 to = valid(output, SIDE_OUTPUTS) ? output + 1 : 0;
  if (load(&tap->output) == to) {
    return;
  }
  ma_atomic_exchange_i32(&tap->output, 0);
  // Two devices must not read one ring: the old one is let finish first.
  for (int i = 0; i < 100 && load(&tap->reading) != 0; i++) {
    ma_sleep(1);
  }
  ma_atomic_exchange_i32(&tap->fresh, 1);
  ma_atomic_exchange_i32(&tap->output, to);
}

void side_tap_gain(int index, float gain) {
  if (valid(index, SIDE_TAPS)) {
    ma_uint32 bits;
    memcpy(&bits, &gain, sizeof(bits));
    ma_atomic_exchange_32(&taps[index].gain, bits);
  }
}

void *side_tap_data(int index) {
  return valid(index, SIDE_TAPS) ? &taps[index] : NULL;
}

void side_tap_filter(float *buffer, unsigned int samples,
                     unsigned int buffer_size, unsigned int channels,
                     float sample_rate, double time, const float *params,
                     uint64_t changed, unsigned int param_count,
                     void *user_data) {
  (void)sample_rate;
  (void)time;
  (void)params;
  (void)changed;
  (void)param_count;
  tap_t *tap = (tap_t *)user_data;
  if (tap == NULL || buffer == NULL || channels == 0) {
    return;
  }
  const ma_int32 output = load(&tap->output);
  // With its device gone, the sound stays in the mix it came from.
  if (output == 0 || load(&outputs[output - 1].alive) == 0) {
    return;
  }
  ma_atomic_exchange_32(&tap->block, samples);
  const ma_uint32 written = load_u(&tap->written);
  const ma_uint32 fill = written - load_u(&tap->taken);
  if (fill + samples + 4 <= RING) {
    const float *left = buffer;
    const float *right = channels > 1 ? buffer + buffer_size : buffer;
    for (unsigned int i = 0; i < samples; i++) {
      float *frame = tap->frames[(written + i) & MASK];
      frame[0] = left[i];
      frame[1] = right[i];
    }
    ma_atomic_exchange_32(&tap->written, written + samples);
  }
  for (unsigned int c = 0; c < channels; c++) {
    memset(buffer + c * buffer_size, 0, sizeof(float) * samples);
  }
}

void side_output_pull(int index, float *out, uint32_t frames) {
  if (valid(index, SIDE_OUTPUTS) && outputs[index].offline) {
    mix(index, out, frames);
  }
}
