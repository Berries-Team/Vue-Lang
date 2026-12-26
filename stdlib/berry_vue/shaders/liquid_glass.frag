#version 300 es
precision highp float;

uniform sampler2D uTajam;
uniform sampler2D uBuram;
uniform vec2 uLayar;
uniform vec2 uPusat;
uniform vec2 uSetengah;
uniform float uRadius;
uniform float uBevel;
uniform float uKuat;
uniform float uFrost;
uniform float uSat;
uniform float uDispersi;
uniform float uKejernihan;
uniform int uKurangiTransparansi;
uniform int uKontrasTinggi;
uniform int uContinuous;
uniform vec4 uTint;
out vec4 hasil;

float bv_len_corner(vec2 v) {
    vec2 a = max(v, 0.0);
    if (uContinuous == 1) {
        return pow(a.x * a.x * a.x * a.x + a.y * a.y * a.y * a.y, 0.25);
    }
    return length(a);
}

float bv_sdf(vec2 p) {
    float r = (uContinuous == 1) ? (uRadius * 1.15) : uRadius;
    vec2 q = abs(p) - (uSetengah - r);
    return bv_len_corner(q) + min(max(q.x, q.y), 0.0) - r;
}

vec3 bv_ambil(vec2 px, float frost) {
    vec2 uv = px / uLayar;
    uv.y = 1.0 - uv.y;
    return mix(texture(uTajam, uv).rgb, texture(uBuram, uv).rgb, frost);
}

void main() {
    vec2 frag = vec2(gl_FragCoord.x, uLayar.y - gl_FragCoord.y);
    vec2 p = frag - uPusat;
    float sd = bv_sdf(p);
    if (sd > 0.5) discard;

    float k = clamp(uKejernihan / 100.0, 0.0, 1.0);
    float frost = mix(uFrost, 0.92, k);
    float tintA = mix(uTint.a, 0.88, k);
    float kuat = uKuat;

    if (uKurangiTransparansi == 1) {
        frost = 1.0;
        tintA = 0.90;
        kuat = 0.0;
    }

    vec2 e = vec2(1.0, 0.0);
    vec2 n = normalize(vec2(
        bv_sdf(p + e.xy) - bv_sdf(p - e.xy),
        bv_sdf(p + e.yx) - bv_sdf(p - e.yx)
    ) + 1e-5);

    float t = clamp(1.0 + sd / max(uBevel, 1.0), 0.0, 1.0);
    vec2 g = n * kuat * pow(t, 2.2);

    vec3 c;
    if (t > 0.0 && kuat > 0.0) {
        c = vec3(
            bv_ambil(frag - g * uDispersi, frost).r,
            bv_ambil(frag - g, frost).g,
            bv_ambil(frag - g * (2.0 - uDispersi), frost).b
        );
    } else {
        c = bv_ambil(frag, frost);
    }

    float lum = dot(c, vec3(0.2126, 0.7152, 0.0722));
    c = mix(vec3(lum), c, uSat);
    c = mix(c, uTint.rgb, tintA);

    float hadap = abs(dot(n, normalize(vec2(-0.55, -0.835))));
    float garis = clamp(1.0 - abs(sd + 1.2) / 1.4, 0.0, 1.0)
                * (0.2 + 0.8 * pow(hadap, 3.0));
    float pendar = pow(t, 4.0) * 0.12 * hadap;
    c = mix(c, vec3(1.0), clamp(garis * 0.9 + pendar, 0.0, 1.0));

    if (uKontrasTinggi == 1 && abs(sd + 0.8) < 1.0) {
        c = mix(c, vec3(1.0), 0.92);
    }

    float alpha = clamp(0.5 - sd, 0.0, 1.0);
    hasil = vec4(clamp(c, 0.0, 1.0), alpha);
}
