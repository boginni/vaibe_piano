#version 460 core
#include <flutter/runtime_effect.glsl>

// The uniforms every note effect is given, in this order
// (NoteEffectsPainter).
uniform vec2 uSize;
uniform float uAge;      // seconds since it was struck
uniform float uReleased; // seconds since it was let go, below 0 while held
uniform float uStrength; // how hard, 0 to 1
uniform vec4 uColor;

out vec4 fragColor;

float hash(float n) { return fract(sin(n) * 43758.5453); }

void main() {
  // The key is at the middle, one unit from the top and the bottom.
  vec2 p = (FlutterFragCoord().xy - uSize * 0.5) / (uSize.y * 0.5);
  float d = length(p);
  float strength = 0.45 + 0.55 * uStrength;
  float let_go = uReleased < 0.0 ? 1.0 : exp(-uReleased * 7.0);

  // Bloom: a tight core in a wide halo, brightest as it is struck.
  float held = 0.3 + 0.7 * exp(-uAge * 5.0);
  float bloom = (0.5 * exp(-d * d * 26.0) + 0.22 * exp(-d * d * 6.0)) *
                held * let_go;

  // A ring running out.
  float ring = exp(-pow((d - uAge * 1.7) * 16.0, 2.0)) * exp(-uAge * 6.0) * 0.5;

  // Sparks thrown up, falling back.
  float sparks = 0.0;
  for (int i = 0; i < 7; i++) {
    float n = float(i) + 1.0;
    float angle = (hash(n * 12.9) - 0.5) * 2.2;
    float speed = 0.8 + hash(n * 78.2) * 0.9;
    vec2 at = vec2(sin(angle), -cos(angle)) * speed * uAge;
    at.y += uAge * uAge * 1.1;
    vec2 off = p - at;
    sparks += exp(-dot(off, off) * 1600.0);
  }
  sparks *= exp(-uAge * 3.2);

  // To nothing before the edge of the square it is drawn in.
  float edge = 1.0 - smoothstep(0.75, 1.0, d);
  float a = clamp((bloom + ring + sparks) * strength * edge, 0.0, 1.0);
  vec3 color = mix(uColor.rgb, vec3(1.0), clamp(sparks + bloom * 0.2, 0.0, 0.7));
  fragColor = vec4(color * a, a);
}
