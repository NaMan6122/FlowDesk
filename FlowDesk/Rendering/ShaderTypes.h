#ifndef ShaderTypes_h
#define ShaderTypes_h

#include <simd/simd.h>

typedef enum VertexInputIndex {
    VertexInputIndexVertices = 0,
    VertexInputIndexUniforms = 1
} VertexInputIndex;

typedef struct {
    float time;
    float deltaTime;
    simd_float2 resolution;
    simd_float2 mouse;
} Uniforms;

typedef struct {
    simd_float2 position;
    simd_float2 texCoord;
} Vertex;

#endif
