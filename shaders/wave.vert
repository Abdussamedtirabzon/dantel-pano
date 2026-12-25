#version 440
layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;
layout(location = 0) out vec2 uv;
layout(location = 2) out float shade;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; float under; vec2 grid; vec2 dim; };
layout(binding = 3) uniform sampler2D disp;
void main() {
    vec4 d = textureLod(disp, (qt_MultiTexCoord0 * (grid - 1.0) + 0.5) / grid, 0.0);
    vec2 p = qt_Vertex.xy + (d.rg * 255.0 - 128.0) * 1.575 * step(0.5, d.a);
    uv = qt_MultiTexCoord0;
    shade = d.b * step(0.5, d.a);
    gl_Position = qt_Matrix * vec4(p, qt_Vertex.zw);
}
