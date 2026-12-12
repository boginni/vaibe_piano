#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uAge;
uniform float uReleased;
uniform float uStrength;
uniform vec4 uColor;

out vec4 fragColor;

void main() {
  vec2 p = (FlutterFragCoord().xy - uSize * 0.5) / (uSize.y * 0.5);
  // It shudders, and settles.
  p.x += sin(uAge * 70.0) * 0.06 * exp(-uAge * 7.0);
  float d = length(p);
  float let_go = uReleased < 0.0 ? 1.0 : exp(-uReleased * 7.0);

  float glow = exp(-d * d * 14.0) * (0.35 + 0.65 * exp(-uAge * 4.0)) * let_go;

  // A broken ring: its edge bends with the angle.
  float bend = 0.02 * sin(atan(p.y, p.x) * 9.0 + uAge * 12.0);
  float ring = exp(-pow((d + bend - 0.15 - uAge * 0.9) * 18.0, 2.0)) *
               exp(-uAge * 4.0);

  float edge = 1.0 - smoothstep(0.75, 1.0, d);
  float a = clamp((glow * 0.5 + ring * 0.5) * edge, 0.0, 1.0);
  fragColor = vec4(uColor.rgb * a, a);
}
