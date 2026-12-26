#version 300 es
precision highp float;

uniform sampler2D uTajam, uBuram;
uniform vec2 uLayar, uPusat, uSetengah;
uniform float uRadius, uBevel, uKuat, uFrost, uSat;
uniform vec4 uTint;
out vec4 hasil;

float sdf(vec2 p) {
  vec2 q = abs(p) - (uSetengah - uRadius);
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - uRadius;
}

vec3 ambil(vec2 px) {
  vec2 uv = px / uLayar;
  uv.y = 1.0 - uv.y;
  return mix(texture(uTajam, uv).rgb, texture(uBuram, uv).rgb, uFrost);
}

void main() {
  vec2 frag = vec2(gl_FragCoord.x, uLayar.y - gl_FragCoord.y);
  vec2 p = frag - uPusat;
  float sd = sdf(p);
  if (sd > 0.5) discard;

  vec2 e = vec2(1.0, 0.0);
  vec2 n = normalize(vec2(sdf(p + e.xy) - sdf(p - e.xy),
                          sdf(p + e.yx) - sdf(p - e.yx)) + 1e-5);

  float t = clamp(1.0 + sd / uBevel, 0.0, 1.0);
  vec2 g = n * uKuat * pow(t, 2.2);
  vec3 c = vec3(ambil(frag - g * 1.04).r,
                ambil(frag - g).g,
                ambil(frag - g * 0.96).b);

  float lum = dot(c, vec3(0.2126, 0.7152, 0.0722));
  c = mix(vec3(lum), c, uSat);
  c = mix(c, uTint.rgb, uTint.a);

  float hadap = abs(dot(n, normalize(vec2(-0.55, -0.835))));
  float garis = clamp(1.0 - abs(sd + 1.2) / 1.4, 0.0, 1.0)
              * (0.2 + 0.8 * pow(hadap, 3.0));
  c = mix(c, vec3(1.0), clamp(garis * 0.9 + pow(t, 4.0) * 0.12 * hadap, 0.0, 1.0));

  hasil = vec4(c, clamp(0.5 - sd, 0.0, 1.0));
}
