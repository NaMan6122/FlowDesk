#include <metal_stdlib>
#include "ShaderTypes.h"

using namespace metal;

struct VertexOut {
    float4 position [[position]];
    float2 texCoord;
};

vertex VertexOut vertexShader(
    const device Vertex* vertices [[buffer(VertexInputIndexVertices)]],
    uint vid [[vertex_id]]
) {
    VertexOut out;
    out.position = float4(vertices[vid].position, 0.0, 1.0);
    out.texCoord = vertices[vid].texCoord;
    return out;
}

fragment float4 fragmentShader(
    VertexOut in [[stage_in]],
    const device Uniforms& uniforms [[buffer(VertexInputIndexUniforms)]]
) {
    float2 uv = in.texCoord;
    float t = uniforms.time;

    float r = 0.5 + 0.5 * sin(t * 0.3 + uv.x * 3.14159);
    float g = 0.5 + 0.5 * sin(t * 0.5 + uv.y * 3.14159 + 2.094);
    float b = 0.5 + 0.5 * sin(t * 0.7 + (uv.x + uv.y) * 1.5 + 4.189);

    return float4(r, g, b, 1.0);
}
