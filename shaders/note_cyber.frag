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

void main() {
  vec2 p = (FlutterFragCoord().xy - uSize * 0.5) / (uSize.y * 0.5);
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
