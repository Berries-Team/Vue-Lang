#version 300 es
precision highp float;

uniform sampler2D uSumber;
uniform vec2 uHalfPixel;
in vec2 vUv;
out vec4 hasil;

void main() {
    vec4 sum = texture(uSumber, vUv) * 4.0;
    sum += texture(uSumber, vUv - uHalfPixel.xy);
    sum += texture(uSumber, vUv + uHalfPixel.xy);
    sum += texture(uSumber, vUv + vec2(uHalfPixel.x, -uHalfPixel.y));
    sum += texture(uSumber, vUv - vec2(uHalfPixel.x, -uHalfPixel.y));
    hasil = sum / 8.0;
}
