#version 460 core
#include <flutter/runtime_effect.glsl>

// The uniforms every note effect is given, in this order
// (NoteEffectsPainter). Every shader uses them all.
uniform vec2 uSize;
uniform float uAge;        // seconds since it was struck
uniform float uReleased;   // seconds since it was let go, below 0 while held
uniform float uStrength;   // how hard, 0 to 1
uniform vec4 uColor;
uniform float uReverb;     // 0 to 2
uniform float uResonance;  // 0 to 2
uniform float uSustain;    // 0 to 1: an organ holds, a piano dies away
uniform float uFade;       // seconds it goes on once let go
uniform float uBrightness; // 0 to 1, the filter's cutoff
uniform float uWobble;     // 0 to 1, the chorus or the modulation
uniform float uSeed;       // 0 to 1, from the note

out vec4 fragColor;

float hash(float n) { return fract(sin(n) * 43758.5453); }

void main() {
  // The key is at the middle, one unit from the top and the bottom.
  vec2 p = (FlutterFragCoord().xy - uSize * 0.5) / (uSize.y * 0.5);
  float strength = 0.45 + 0.55 * uStrength;
  float gone = uReleased < 0.0 ? 0.0 : clamp(uReleased / uFade, 0.0, 1.0);
  float let_go = 1.0 - gone * gone * (3.0 - 2.0 * gone);

  // Let go, the light spreads as it fades.
  float d = length(p) / (1.0 + 0.6 * gone);

  // Held, it breathes: a sustained sound steadily, a struck one dying away.
  float held = mix(exp(-uAge * 1.4), 1.0, uSustain);
  float breath = 1.0 + 0.18 * uSustain *
                 sin(uAge * (2.0 + 7.0 * uWobble) + uSeed * 6.28);
  float flash = exp(-uAge * 5.0);

  // A tight core in a halo as wide as the room.
  float halo_width = 6.0 / (1.0 + 1.2 * uReverb);
  float core = exp(-d * d * (26.0 + 14.0 * uResonance));
  float halo = exp(-d * d * halo_width);
  float bloom = (0.5 * core + 0.22 * halo) * (0.3 + 0.7 * max(flash, held)) *
                breath * let_go;

  // The strike's ring, then one more each time the room answers.
  float sharp = 16.0 * (1.0 + 0.8 * uResonance);
  float from_ring = (d - uAge * 1.7) * sharp;
  float rings = exp(-from_ring * from_ring) * flash * 0.5;
  for (int i = 1; i < 4; i++) {
    float n = float(i);
    float echo = clamp(uReverb * 1.5 - (n - 1.0) * 0.5, 0.0, 1.0);
    float age = uAge - n * 0.22;
    float from_echo = (d - age * 1.3) * sharp;
    rings += step(0.0, age) * echo * 0.3 / n *
             exp(-from_echo * from_echo) * exp(-age * 3.0);
  }

  // Sparks thrown up, falling back; more as it is struck harder.
  float sparks = 0.0;
  for (int i = 0; i < 9; i++) {
    float n = float(i) + 1.0 + uSeed * 31.0;
    float on = step(float(i), 3.0 + uStrength * 6.0);
    float angle = (hash(n * 12.9) - 0.5) * 2.2;
    float speed = 0.8 + hash(n * 78.2) * 0.9;
    vec2 at = vec2(sin(angle), -cos(angle)) * speed * uAge;
    at.y += uAge * uAge * 1.1;
    vec2 off = p - at;
    sparks += on * exp(-dot(off, off) * 1600.0);
  }
  sparks *= exp(-uAge * 3.2);

  // To nothing before the edge of the square it is drawn in.
  float edge = 1.0 - smoothstep(0.75, 1.0, length(p));
  float a = clamp((bloom + rings + sparks) * strength * edge, 0.0, 1.0);
  float white = clamp(sparks + bloom * (0.1 + 0.3 * uBrightness), 0.0, 0.75);
  vec3 color = mix(uColor.rgb, vec3(1.0), white);
  fragColor = vec4(color * a, a);
}
