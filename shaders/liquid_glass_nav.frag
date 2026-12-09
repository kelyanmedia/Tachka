#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uStrength;
uniform vec2 uBarSize;
uniform sampler2D uTexture;

out vec4 fragColor;

void main() {
  vec2 tex = max(uSize, vec2(1.0));
  vec2 bar = max(uBarSize, vec2(1.0));
  vec2 uv = FlutterFragCoord().xy / tex;

  // Snapshot often includes extra pixels above the pill. Zoom around the
  // bar center so we show widgets behind the nav, not the row above.
  vec2 barUv = bar / tex;
  float tall = step(bar.y * 1.08, tex.y);
  vec2 center = mix(vec2(0.5), vec2(0.5, 1.0 - 0.5 * barUv.y), tall);

  vec2 halfBar = max(barUv * 0.5, vec2(0.001));
  vec2 p = (uv - center) / halfBar;
  float mag = 1.0 / 1.10;
  vec2 suv = center + (uv - center) * mag;
  suv = clamp(suv, 0.002, 0.998);

#ifdef IMPELLER_TARGET_OPENGLES
  vec2 texUV = vec2(suv.x, 1.0 - suv.y);
#else
  vec2 texUV = suv;
#endif

  vec2 px = vec2(4.0 / tex.x, 4.0 / tex.y);
  vec3 col = texture(uTexture, texUV).rgb * 0.36;
  col += texture(uTexture, texUV + vec2(px.x, 0.0)).rgb * 0.16;
  col += texture(uTexture, texUV - vec2(px.x, 0.0)).rgb * 0.16;
  col += texture(uTexture, texUV + vec2(0.0, px.y)).rgb * 0.16;
  col += texture(uTexture, texUV - vec2(0.0, px.y)).rgb * 0.16;

  float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
  col = mix(vec3(lum), col, 1.18);
  col = mix(col, vec3(1.0), 0.02);

  float sheen = smoothstep(0.48, 0.12, abs(p.y + 0.35)) * 0.06;
  col += vec3(sheen);

  fragColor = vec4(col, 1.0);
}
