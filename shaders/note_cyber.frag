#version 460 core
#include <flutter/runtime_effect.glsl>

// The same uniforms as every note effect, in this order (note_glow.frag).
uniform vec2 uSize;
uniform float uAge;
uniform float uReleased;
uniform float uStrength;
uniform vec4 uColor;
uniform float uReverb;
uniform float uResonance;
uniform float uSustain;
uniform float uFade;
uniform float uBrightness;
uniform float uWobble;
uniform float uSeed;
uniform float uLeftHand; // 1 for a song's left hand: the style's sibling

out vec4 fragColor;

float hash(float n) { return fract(sin(n) * 43758.5453); }

float hash2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float box(vec2 p, float size) {
  vec2 d = abs(p) - vec2(size);
  return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

vec2 turn(vec2 p, float angle) {
  float c = cos(angle);
  float s = sin(angle);
  return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

// The neon frame, as it stands at a time.
float frame(vec2 p, float age, float size) {
  float d = box(turn(p, age * (0.6 + 1.6 * uWobble) + uSeed * 3.14), size);
  float line = exp(-abs(d) * 90.0 / (1.0 + 0.6 * uResonance));
  return line + 0.35 * exp(-abs(d) * 14.0);
}

// The left hand's: a radar. A beam sweeps round, its trail fading behind it;
// rings spread from the key on the strike, more in a larger room; blips
// light where the beam has just passed. Let go, it breaks into pixels.
vec4 radar(vec2 p) {
  const float TAU = 6.2831853;
  float gone = uReleased < 0.0 ? 0.0 : clamp(uReleased / uFade, 0.0, 1.0);
  float held = mix(exp(-uAge * 1.2), 1.0, uSustain);
  float d = length(p);
  float reach = (0.36 + 0.12 * uStrength) * (1.0 + 0.5 * gone);
  float inside = 1.0 - smoothstep(reach - 0.01, reach + 0.01, d);

  // The scope: its rim, two rings inside and a faint cross.
  float lines = exp(-abs(d - reach) * 140.0) * 0.8 +
                exp(-abs(d - reach * 0.66) * 160.0) * 0.25 +
                exp(-abs(d - reach * 0.33) * 160.0) * 0.25;
  vec2 cross_lines = exp(-abs(p) * 260.0) * inside * 0.18;
  float scope = (lines + cross_lines.x + cross_lines.y) * (0.6 + 0.4 * held);

  // The beam, and the trail it leaves.
  float turn_rate = 2.2 + 3.0 * uResonance + 1.5 * uWobble * sin(uAge * 2.0);
  float beam_angle = uAge * turn_rate + uSeed * TAU;
  float behind = mod(beam_angle - atan(p.y, p.x), TAU);
  float trail = exp(-behind * (1.6 + 1.6 * uResonance)) * inside * 0.75 *
                (0.35 + 0.65 * held);
  float beam = exp(-behind * 40.0) * inside * (0.5 + 0.5 * held);

  // Rings out from the key on the strike, one more for each echo of the room.
  float pings = 0.0;
  for (int i = 0; i < 4; i++) {
    float n = float(i);
    float on = n < 1.0 ? 1.0 : clamp(uReverb * 1.2 - (n - 1.0) * 0.4, 0.0, 1.0);
    float age = uAge - n * 0.18;
    float from_ping = (d - age * 0.9) * 50.0;
    pings += step(0.0, age) * on * exp(-from_ping * from_ping) * exp(-age * 3.0) *
             inside / (1.0 + n);
  }

  // Blips, lit as the beam passes them.
  float blips = 0.0;
  for (int i = 0; i < 6; i++) {
    float k = float(i) + uSeed * 71.0;
    float on = step(float(i), 2.0 + uStrength * 4.0);
    float angle = hash(k * 3.7) * TAU;
    float r = reach * (0.2 + 0.75 * hash(k * 9.1));
    vec2 at = vec2(cos(angle), sin(angle)) * r;
    float since = mod(beam_angle - angle, TAU);
    vec2 off = p - at;
    blips += on * (exp(-dot(off, off) * 1500.0) * 1.6 + exp(-dot(off, off) * 200.0) * 0.25) *
             exp(-since * 0.9);
  }
  blips *= 0.4 + 0.6 * held;

  vec3 cyan = vec3(0.1, 1.0, 0.95);
  vec3 tint = mix(uColor.rgb, vec3(1.0), 0.25 * uBrightness);
  vec3 color = (scope + trail) * tint + (beam + pings) * mix(tint, cyan, 0.6) +
               blips * vec3(1.0);
  float a = clamp((scope + trail + beam + pings) * (0.6 + 0.4 * uStrength) + blips,
                  0.0, 1.0);

  float pixel = hash2(floor(p * 28.0) + uSeed * 13.0);
  a *= 1.0 - smoothstep(pixel - 0.05, pixel + 0.05, gone * 1.1);

  float edge = 1.0 - smoothstep(0.75, 1.0, d);
  a *= edge;
  return vec4(min(color, vec3(1.0)) * a, a);
}

void main() {
  vec2 p = (FlutterFragCoord().xy - uSize * 0.5) / (uSize.y * 0.5);
  if (uLeftHand > 0.5) {
    fragColor = radar(p);
    return;
  }
  float gone = uReleased < 0.0 ? 0.0 : clamp(uReleased / uFade, 0.0, 1.0);
  float held = mix(exp(-uAge * 1.3), 1.0, uSustain);

  // Rows slip sideways now and then, more with resonance.
  float row = floor(p.y * 14.0);
  float tick = floor(uAge * 15.0);
  float slip = step(0.93 - 0.12 * uResonance, hash(row * 7.3 + tick + uSeed * 91.0));
  p.x += slip * (hash(row + tick * 3.1) - 0.5) * 0.12;

  // The frame grows a little as it is struck, pulses while held, and opens
  // out once let go.
  float size = (0.15 + 0.1 * uStrength) * (1.0 + 0.08 * uSustain * sin(uAge * 6.0)) *
               (1.0 + 0.8 * gone);
  float split = 0.012 * (1.0 + uResonance) * (0.4 + exp(-uAge * 3.0));
  vec3 neon = vec3(frame(p + vec2(split, 0.0), uAge, size),
                   frame(p, uAge, size),
                   frame(p - vec2(split, 0.0), uAge, size));

  // The room repeats the frame, larger and later.
  float echoes = 0.0;
  for (int i = 1; i < 4; i++) {
    float n = float(i);
    float on = clamp(uReverb * 1.2 - (n - 1.0) * 0.4, 0.0, 1.0);
    echoes += on * pow(0.55, n) * frame(p, uAge - n * 0.12, size * (1.0 + 0.35 * n));
  }

  // Bars above the frame, jumping on a digital clock.
  float bars = 0.0;
  float column = floor((p.x + 0.3) / 0.12);
  float above = -p.y - size * 1.5 - 0.04;
  if (column >= 0.0 && column < 5.0 && above > 0.0) {
    float step_time = floor(uAge * (8.0 + 10.0 * uResonance));
    float level = (0.12 + 0.38 * hash(column * 13.1 + step_time + uSeed * 47.0)) *
                  held * (0.5 + 0.5 * uStrength);
    float cell_y = fract(above / 0.04);
    float cell_x = fract((p.x + 0.3) / 0.12);
    float lit = step(above, level) * step(0.18, cell_y) * step(0.12, cell_x) *
                step(cell_x, 0.88);
    bars = lit * 0.55;
  }

  // A line sweeping up from the key as it is struck.
  float sweep_y = -uAge * 2.2;
  float from_sweep = p.y - sweep_y;
  float sweep = exp(-from_sweep * from_sweep * 900.0) * exp(-uAge * 2.0) *
                (1.0 - smoothstep(0.4, 0.7, abs(p.x)));

  // A faint grid around it while it sounds.
  vec2 cell = 0.5 - abs(fract(p * 10.0) - 0.5);
  float grid = (1.0 - smoothstep(0.0, 0.04, min(cell.x, cell.y))) * 0.08 * held *
               exp(-dot(p, p) * 4.0);

  vec3 cyan = vec3(0.1, 1.0, 0.95);
  vec3 magenta = vec3(1.0, 0.15, 0.85);
  vec3 tint = mix(uColor.rgb, vec3(1.0), 0.25 * uBrightness);
  vec3 color = neon.g * tint + vec3(neon.r * magenta.r, 0.0, neon.b * cyan.b) * 0.6 +
               echoes * mix(tint, cyan, 0.5) + bars * mix(tint, magenta, 0.3) +
               (sweep + grid) * cyan;
  float a = clamp(max(max(neon.r, neon.g), neon.b) * (0.7 + 0.3 * uStrength) * max(held, 0.45) +
                  echoes + bars + sweep + grid,
                  0.0, 1.0);

  // Let go, it breaks up into pixels that blink out.
  float pixel = hash2(floor(p * 28.0) + uSeed * 13.0);
  a *= 1.0 - smoothstep(pixel - 0.05, pixel + 0.05, gone * 1.1);

  float edge = 1.0 - smoothstep(0.75, 1.0, length(p));
  a *= edge;
  fragColor = vec4(min(color, vec3(1.0)) * a, a);
}
