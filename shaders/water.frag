#version 460 core
#include <flutter/runtime_effect.glsl>

// Water seen through the side of a glass tank: colour by depth, slow clouds of
// light, soft shafts from the surface and a faint net of caustics.

precision highp float;

uniform vec2 uSize;
uniform float uTime;
uniform float uTop;     // y of the calm surface
uniform float uLight;   // strength of the light, lower in the dark theme
uniform float uShade;   // how much the corners darken
uniform vec3 uShallow;
uniform vec3 uMid;
uniform vec3 uDeep;

out vec4 fragColor;

float caustic(vec2 p, float t) {
  float c = 0.0;
  vec2 q = p;
  for (int i = 0; i < 4; i++) {
    float k = float(i) + 1.0;
    q = p + vec2(cos(t * (0.7 + 0.13 * k) - q.x) + sin(t * 0.6 + q.y),
                 sin(t * (0.6 + 0.11 * k) - q.y) + cos(t * 0.7 + q.x));
    c += 1.0 / (0.35 + 6.0 * abs(sin(q.x) * cos(q.y)));
  }
  return pow(clamp(c / 9.0, 0.0, 1.0), 2.4);
}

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

void main() {
  vec2 p = FlutterFragCoord().xy;
  float w = uSize.x;
  float depth = clamp((p.y - uTop) / max(uSize.y - uTop, 1.0), 0.0, 1.0);
  float below = max(p.y - uTop, 0.0) / w;

  vec3 col = depth < 0.45
      ? mix(uShallow, uMid, smoothstep(0.0, 0.45, depth))
      : mix(uMid, uDeep, smoothstep(0.45, 1.0, depth));

  // Lighter and greener water drifts through.
  vec2 uv = p / w;
  float t = uTime * 0.06;
  float a1 = noise(uv * 2.3 + vec2(t, -t * 0.7));
  float a2 = noise(uv * 2.0 + vec2(7.3 - t * 0.8, 2.1 + t * 0.5) + a1 * 0.9);
  col = mix(col, uShallow * 0.75 + 0.25 * vec3(0.62, 0.92, 1.0), smoothstep(0.42, 0.95, a1) * 0.55 * (1.0 - 0.45 * depth));
  col = mix(col, uShallow * vec3(0.70, 1.02, 1.03), smoothstep(0.50, 0.95, a2) * 0.42 * (1.0 - 0.6 * depth));

  // Shafts fan out from a point above the tank.
  vec2 from = vec2(w * 0.24, uTop - w * 0.75);
  vec2 d = p - from;
  float a = atan(d.x, d.y);
  float rays = sin(a * 21.0 + uTime * 0.21) * 0.5
             + sin(a * 37.0 - uTime * 0.16 + 1.3) * 0.32
             + sin(a * 9.0 + uTime * 0.09 + 4.0) * 0.42;
  rays = smoothstep(0.15, 1.1, rays);
  col += rays * uLight * 0.17 * exp(-below * 2.0) * vec3(0.72, 0.92, 1.0);

  // Caustics fade with depth.
  float net = caustic(vec2(p.x, p.y * 1.7) / w * 15.0, uTime * 0.55);
  col += net * uLight * 0.20 * exp(-below * 4.2) * vec3(0.75, 0.95, 1.0);

  // A bright skin right under the surface.
  col += uLight * 0.22 * exp(-below * 46.0) * vec3(0.8, 0.95, 1.0);

  // Corners fall away.
  vec2 v = p / uSize - 0.5;
  col *= 1.0 - uShade * smoothstep(0.32, 0.86, length(v * vec2(0.9, 1.0)));

  // Break up banding.
  float n = fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
  col += (n - 0.5) / 200.0;
  fragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}
