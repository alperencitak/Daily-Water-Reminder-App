#version 460 core
#include <flutter/runtime_effect.glsl>

// Slow ribbons of light on a plain ground, in the colours of an AuroraLook.

precision highp float;

uniform vec2 uSize;
uniform float uTime;
uniform float uEnergy;  // 0 resting, 1 while the AI is working
uniform vec3 uGround;
uniform vec3 uFirst;
uniform vec3 uSecond;
uniform vec3 uThird;

out vec4 fragColor;

float hash(vec2 p) {
  p = fract(p * vec2(123.34, 345.45));
  p += dot(p, p + 34.345);
  return fract(p.x * p.y);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
  return noise(p) * 0.55 + noise(p * 2.03 + 7.1) * 0.29 + noise(p * 4.1 + 3.7) * 0.16;
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  float s = max(min(uSize.x, uSize.y * 1.6), 1.0);
  vec2 uv = p / s;
  float t = uTime * (0.07 + 0.16 * uEnergy);

  vec2 q = vec2(fbm(uv * 1.7 + vec2(t, -t * 0.6)),
                fbm(uv * 1.7 + vec2(5.2 - t * 0.7, 1.3 + t)));
  float a = fbm(uv * 1.5 + q * 1.9 + t * 0.4);
  float b = fbm(uv * 1.3 - q * 1.6 + 9.7 - t * 0.3);

  vec3 col = uGround;
  // Light gathers in the upper right; text sits on the dark side.
  vec2 k = p / uSize;
  float glow = smoothstep(1.25, 0.05, length((k - vec2(0.95, 0.02)) * vec2(0.95, 0.8)));
  glow = mix(glow, 0.75, 0.25 * uEnergy);
  col = mix(col, uFirst, smoothstep(0.30, 0.74, a) * glow * 0.95);
  col = mix(col, uSecond, smoothstep(0.42, 0.80, b) * glow * 0.80);
  col = mix(col, uThird, smoothstep(0.52, 0.86, q.x) * glow * glow * 0.60);

  float n = fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
  col += (n - 0.5) / 160.0;
  fragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}
