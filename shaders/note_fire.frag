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

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), u.x),
             mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), u.x),
             u.y);
}

float fbm(vec2 p) {
  float sum = 0.0;
  float amp = 0.5;
  for (int i = 0; i < 4; i++) {
    sum += amp * noise(p);
    p *= 2.03;
    amp *= 0.5;
  }
  return sum;
}

// Embers, smoke and flame, from cold to hot.
vec3 heat(float t, float bright) {
  vec3 red = vec3(0.55, 0.05, 0.02);
  vec3 orange = vec3(1.0, 0.42, 0.05);
  vec3 yellow = vec3(1.0, 0.86, 0.35);
  vec3 white = mix(vec3(1.0, 0.97, 0.88), vec3(0.75, 0.88, 1.0), bright * 0.6);
  vec3 c = mix(red, orange, smoothstep(0.0, 0.4, t));
  c = mix(c, yellow, smoothstep(0.35, 0.75, t));
  return mix(c, white, smoothstep(0.7, 1.0, t) * (0.4 + 0.6 * bright));
}

void main() {
  vec2 p = (FlutterFragCoord().xy - uSize * 0.5) / (uSize.y * 0.5);
  float x = p.x;
  float h = -p.y;

  float gone = uReleased < 0.0 ? 0.0 : clamp(uReleased / uFade, 0.0, 1.0);

  // A struck sound flares and sinks to a low flame; a held one keeps burning
  // tall. Let go, the flame drops first, the embers last.
  float flare = 0.6 * exp(-uAge * 4.0);
  float burn = mix(0.3 + 0.7 * exp(-uAge * 0.9), 1.0, uSustain);
  float tall = (0.4 + 0.45 * uStrength) * (burn + flare) *
               max(0.0, 1.0 - gone * 1.8);

  float speed = 2.4 + 2.0 * uResonance;
  float sway = (0.06 + 0.25 * uWobble) * sin(uAge * 3.0 + h * 4.0 + uSeed * 9.0);
  vec2 q = vec2(x * 3.2 + sway * 3.0, h * 2.6 - uAge * speed) + uSeed * 17.0;
  float n = fbm(q);
  float tongues = pow(n, 1.0 + 0.8 * uResonance);

  float width = 0.32 * (1.0 - clamp(h / max(tall, 0.001), 0.0, 1.0)) + 0.04;
  float body = 1.0 - smoothstep(0.0, width * (0.6 + 0.9 * tongues),
                                abs(x + sway * h));
  float top = 1.0 - smoothstep(tall * 0.55, tall * 1.1,
                               h + (tongues - 0.5) * 0.35 * tall);
  float flame = body * top * smoothstep(-0.06, 0.02, h);
  float flicker = 0.85 + 0.15 * sin(uAge * (18.0 + 30.0 * uResonance) + n * 6.0);
  flame *= flicker;

  // Smoke above it, as high as the room is large.
  float smoke_top = tall * (1.2 + uReverb);
  float smoke = uReverb * 0.22 * fbm(q * 0.6 + vec2(0.0, uAge)) *
                smoothstep(tall * 0.4, tall, h) *
                (1.0 - smoothstep(smoke_top * 0.7, smoke_top, h)) *
                (1.0 - smoothstep(0.1, 0.35, abs(x))) * (1.0 - gone);

  // Embers rising, more once it is let go.
  float embers = 0.0;
  for (int i = 0; i < 10; i++) {
    float k = float(i) + uSeed * 53.0;
    float rate = 0.5 + hash(k * 3.1) * 0.7;
    float t = fract(uAge * rate + hash(k * 7.7));
    vec2 at = vec2((hash(k * 1.3) - 0.5) * 0.35 +
                       sin(t * 6.0 + k) * 0.05 * (1.0 + 2.0 * uWobble),
                   -t * (0.7 + 0.5 * uStrength));
    vec2 off = p - at;
    embers += exp(-dot(off, off) * 2600.0) * (1.0 - t);
  }
  float ember_glow = mix(0.25 * max(uSustain, exp(-uAge * 1.5)), 1.0,
                         step(0.0, uReleased)) * (1.0 - gone);

  // A hot spot where the key is.
  float spot = exp(-dot(p, p) * 60.0) * (0.4 + 0.6 * exp(-uAge * 3.0)) *
               (1.0 - gone);

  float t = clamp(flame * (0.7 + 0.5 * uStrength) + spot, 0.0, 1.0);
  vec3 fire = heat(t, uBrightness);
  // The instrument's color shows at the tips.
  fire = mix(fire, uColor.rgb, 0.35 * (1.0 - t));
  vec3 color = fire * (flame + spot) + heat(0.85, uBrightness) * embers * ember_glow +
               vec3(0.35) * smoke;
  float a = clamp(flame + spot + embers * ember_glow + smoke, 0.0, 1.0);

  float edge = 1.0 - smoothstep(0.75, 1.0, length(p));
  a *= edge;
  fragColor = vec4(min(color * edge, vec3(a)), a);
}
