#version 300 es
precision highp float;

uniform sampler2D uSumber;
uniform vec2 uHalfPixel;
in vec2 vUv;
out vec4 hasil;

void main() {
    vec4 sum = vec4(0.0);
    sum += texture(uSumber, vUv + vec2(-uHalfPixel.x * 2.0, 0.0));
    sum += texture(uSumber, vUv + vec2(-uHalfPixel.x, uHalfPixel.y)) * 2.0;
    sum += texture(uSumber, vUv + vec2(0.0, uHalfPixel.y * 2.0));
    sum += texture(uSumber, vUv + vec2(uHalfPixel.x, uHalfPixel.y)) * 2.0;
    sum += texture(uSumber, vUv + vec2(uHalfPixel.x * 2.0, 0.0));
    sum += texture(uSumber, vUv + vec2(uHalfPixel.x, -uHalfPixel.y)) * 2.0;
    sum += texture(uSumber, vUv + vec2(0.0, -uHalfPixel.y * 2.0));
    sum += texture(uSumber, vUv + vec2(-uHalfPixel.x, -uHalfPixel.y)) * 2.0;
    hasil = sum / 12.0;
}
