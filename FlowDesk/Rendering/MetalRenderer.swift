import MetalKit

final class MetalRenderer: NSObject, MTKViewDelegate {
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private let pipelineState: MTLRenderPipelineState
    private let vertexBuffer: MTLBuffer
    private let uniformBuffer: MTLBuffer
    private let startTime: CFTimeInterval
    private var lastFrameTime: CFTimeInterval
    private var viewportSize: SIMD2<Float> = .zero

    init(device: MTLDevice, pixelFormat: MTLPixelFormat) throws {
        self.device = device

        guard let commandQueue = device.makeCommandQueue() else {
            throw RendererError.commandQueueCreationFailed
        }
        self.commandQueue = commandQueue

        guard let library = device.makeDefaultLibrary() else {
            throw RendererError.libraryNotFound
        }
        guard let vertexFunc = library.makeFunction(name: "vertexShader"),
              let fragmentFunc = library.makeFunction(name: "fragmentShader") else {
            throw RendererError.functionNotFound
        }

        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.vertexFunction = vertexFunc
        pipelineDescriptor.fragmentFunction = fragmentFunc
        pipelineDescriptor.colorAttachments[0].pixelFormat = pixelFormat

        self.pipelineState = try device.makeRenderPipelineState(descriptor: pipelineDescriptor)

        let quadVertices: [Vertex] = [
            Vertex(position: SIMD2<Float>(-1, -1), texCoord: SIMD2<Float>(0, 1)),
            Vertex(position: SIMD2<Float>( 1, -1), texCoord: SIMD2<Float>(1, 1)),
            Vertex(position: SIMD2<Float>(-1,  1), texCoord: SIMD2<Float>(0, 0)),
            Vertex(position: SIMD2<Float>( 1,  1), texCoord: SIMD2<Float>(1, 0)),
        ]

        guard let vertexBuffer = device.makeBuffer(
            bytes: quadVertices,
            length: MemoryLayout<Vertex>.stride * quadVertices.count,
            options: .storageModeShared
        ) else {
            throw RendererError.bufferCreationFailed
        }
        self.vertexBuffer = vertexBuffer

        guard let uniformBuffer = device.makeBuffer(
            length: MemoryLayout<Uniforms>.stride,
            options: .storageModeShared
        ) else {
            throw RendererError.bufferCreationFailed
        }
        self.uniformBuffer = uniformBuffer

        let now = CACurrentMediaTime()
        self.startTime = now
        self.lastFrameTime = now

        super.init()
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        viewportSize = SIMD2<Float>(Float(size.width), Float(size.height))
    }

    func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let passDescriptor = view.currentRenderPassDescriptor else { return }

        let now = CACurrentMediaTime()
        var uniforms = Uniforms(
            time: Float(now - startTime),
            deltaTime: Float(now - lastFrameTime),
            resolution: viewportSize,
            mouse: SIMD2<Float>(0, 0)
        )
        lastFrameTime = now
        memcpy(uniformBuffer.contents(), &uniforms, MemoryLayout<Uniforms>.size)

        guard let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: passDescriptor) else { return }

        encoder.setRenderPipelineState(pipelineState)
        encoder.setVertexBuffer(vertexBuffer, offset: 0, index: Int(VertexInputIndexVertices.rawValue))
        encoder.setVertexBuffer(uniformBuffer, offset: 0, index: Int(VertexInputIndexUniforms.rawValue))
        encoder.setFragmentBuffer(uniformBuffer, offset: 0, index: Int(VertexInputIndexUniforms.rawValue))
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)

        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}

enum RendererError: Error {
    case commandQueueCreationFailed
    case libraryNotFound
    case functionNotFound
    case bufferCreationFailed
}
