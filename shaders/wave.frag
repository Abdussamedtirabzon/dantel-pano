#version 440
layout(location = 0) in vec2 uv;
layout(location = 2) in float shade;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; float under; vec2 grid; vec2 dim; };
layout(binding = 1) uniform sampler2D source;
void main() {
    vec4 c = texture(source, uv);
    c.rgb *= 1.0 - shade;
    // altta kart varken dantelin astarı: kumaşla birlikte kalkar
    float veil = step(0.04, c.a) * under * 0.55;
    c += vec4(vec3(0.07, 0.06, 0.09) * veil, veil) * (1.0 - c.a);
    fragColor = c * qt_Opacity;
}
