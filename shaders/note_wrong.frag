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

void main() {
  vec2 p = (FlutterFragCoord().xy - uSize * 0.5) / (uSize.y * 0.5);
  // It shudders, first toward its hand's side, and settles.
  p.x += sin(uAge * 70.0) * (1.0 - 2.0 * uLeftHand) * (0.06 + 0.02 * uResonance) *
         exp(-uAge * 7.0);
  float d = length(p);
  float gone = uReleased < 0.0 ? 0.0 : clamp(uReleased / uFade, 0.0, 1.0);
  float let_go = 1.0 - gone;

  float held = mix(exp(-uAge * 1.5), 1.0, uSustain);
  float glow = exp(-d * d * 14.0) * (0.35 + 0.65 * max(exp(-uAge * 4.0), held * 0.5)) *
               let_go;

  // A broken ring: its edge bends with the angle.
  float bend = 0.02 * (1.0 + uWobble) * sin(atan(p.y, p.x) * 9.0 + uAge * 12.0 + uSeed * 6.28);
  float from_ring = (d + bend - 0.15 - uAge * (0.9 + 0.3 * uReverb)) * 18.0;
  float ring = exp(-from_ring * from_ring) *
               exp(-uAge * 4.0);

  float edge = 1.0 - smoothstep(0.75, 1.0, d);
  float a = clamp((glow * 0.5 + ring * 0.5) * (0.6 + 0.4 * uStrength) * edge, 0.0, 1.0);
  vec3 color = mix(uColor.rgb, vec3(1.0), 0.15 * uBrightness * glow);
  fragColor = vec4(color * a, a);
}
