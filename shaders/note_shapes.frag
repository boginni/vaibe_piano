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

const float TAU = 6.2831853;

vec2 turn(vec2 p, float angle) {
  float c = cos(angle);
  float s = sin(angle);
  return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

// A regular polygon of so many sides, its corners at radius r.
float polygon(vec2 p, float sides, float r) {
  float slice = TAU / sides;
  float angle = mod(atan(p.y, p.x) + slice * 0.5, slice) - slice * 0.5;
  return length(p) * cos(angle) - r * cos(slice * 0.5);
}

// Filled and soft with no resonance, a sharp outline with much.
float drawn(float d, float hard) {
  float fill = (1.0 - smoothstep(-0.006, 0.006, d)) * (1.0 - hard) * 0.55;
  float line = exp(-abs(d) * 110.0) * (0.35 + 0.65 * hard);
  return fill + line;
}

void main() {
  vec2 p = (FlutterFragCoord().xy - uSize * 0.5) / (uSize.y * 0.5);
  float gone = uReleased < 0.0 ? 0.0 : clamp(uReleased / uFade, 0.0, 1.0);
  // The left hand's are mirrored, turning the other way, and hollow.
  float mirror = 1.0 - 2.0 * uLeftHand;
  float hard = mix(clamp(uResonance * 0.5, 0.0, 1.0), 1.0, uLeftHand);
  float held = mix(exp(-uAge * 0.9), 1.0, uSustain);

  // The note's own polygon turns slowly around the key.
  float own_sides = 3.0 + mod(floor(uSeed * 127.0), 4.0);
  float anchor_size = (0.1 + 0.06 * uStrength) * (1.0 + 0.1 * sin(uAge * 4.0)) *
                      (1.0 - 0.6 * gone);
  float anchor = drawn(polygon(turn(p, uAge * 0.7 * mirror), own_sides, anchor_size), hard) *
                 (0.4 + 0.6 * held) * (1.0 - gone);

  // Shapes thrown out on the strike settle into an orbit while it sounds: a
  // held sound keeps them close, a struck one lets them drift away. Let go,
  // they fly off spinning. The room brings more of them, farther out.
  float count = 3.0 + floor(uReverb * 1.5);
  float orbit = (0.28 + 0.12 * uStrength + 0.08 * uReverb) * (1.0 - exp(-uAge * 8.0));
  orbit += uAge * 0.22 * (1.0 - uSustain) + gone * gone * 0.9;
  orbit *= 1.0 + 0.12 * uWobble * sin(uAge * 5.0);

  float shapes = 0.0;
  float ghosts = 0.0;
  vec3 tinted = vec3(0.0);
  for (int i = 0; i < 6; i++) {
    float n = float(i);
    float on = step(n, count - 1.0);
    float direction = (mod(n, 2.0) * 2.0 - 1.0) * mirror;
    float spin = uAge * (0.8 + 1.5 * uWobble) * direction;
    float angle = n * TAU / count + spin + uAge * 0.6 * uLeftHand * mirror +
                  gone * 3.0 * direction;
    vec2 at = vec2(cos(angle), sin(angle)) * orbit;
    float sides = 3.0 + mod(floor(uSeed * 127.0) + n, 4.0);
    float size = 0.07 * (0.7 + 0.6 * uStrength) * (0.4 + 0.6 * held) * (1.0 - gone);
    vec2 local = turn(p - at, uAge * (1.5 + n * 0.3) * direction + gone * 6.0);
    float shape = drawn(polygon(local, sides, size), hard) * on;

    // Where it was a moment before, faint, while the room rings.
    float before = angle - 0.35 * direction;
    vec2 then = vec2(cos(before), sin(before)) * orbit;
    ghosts += exp(-abs(polygon(turn(p - then, uAge), sides, size)) * 70.0) *
              on * clamp(uReverb, 0.0, 1.0) * 0.3;

    shapes += shape;
    vec3 shade = mix(uColor.rgb, vec3(1.0), mod(n, 2.0) * 0.35 * uBrightness);
    tinted += shade * shape;
  }

  float a = clamp(anchor + shapes + ghosts, 0.0, 1.0);
  vec3 color = tinted + uColor.rgb * (anchor + ghosts) * (0.8 + 0.2 * uBrightness);

  float edge = 1.0 - smoothstep(0.75, 1.0, length(p));
  a *= edge;
  fragColor = vec4(min(color * edge, vec3(a)), a);
}
