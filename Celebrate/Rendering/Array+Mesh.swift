import simd

/// Triangle lists for the basic solids.
extension Array where Element == Vertex {
    static func mesh(_ kind: MeshKind) -> Self {
        switch kind {
        case .box: box()
        case .sphere: surface(slices: 20, stacks: 14) { u, v in
            let theta = v * .pi
            let phi = u * 2 * .pi
            let n = SIMD3<Float>(sin(theta) * cos(phi), cos(theta), sin(theta) * sin(phi))
            return Vertex(n * 0.5, n)
        }
        case .cone: surface(slices: 16, stacks: 1) { u, v in
            // Apex at the top (y = 1), base of radius 0.5 at y = 0.
            let phi = u * 2 * .pi
            let side = SIMD3<Float>(cos(phi), 0, sin(phi))
            return Vertex(side * (0.5 * v) + [0, 1 - v, 0], normalize(side + [0, 0.5, 0]))
        }
        case .cylinder: surface(slices: 14, stacks: 1) { u, v in
            let phi = u * 2 * .pi
            let side = SIMD3<Float>(cos(phi), 0, sin(phi))
            return Vertex(side * 0.5 + [0, 1 - v, 0], side)
        }
        case .pyramid: pyramid()
        case .rounded: surface(slices: 40, stacks: 24, roundedPoint)
        // A thin circle facing the viewer, one unit across.
        case .ring: surface(slices: 96, stacks: 1) { u, v in
            let phi = u * 2 * .pi
            let radius = 0.5 - v * 0.007
            return Vertex([cos(phi) * radius, sin(phi) * radius, 0], [0, 0, 1])
        }
        case .heart: surface(slices: 72, stacks: 24, heartPoint)
        case .ground: surface(slices: 1, stacks: 1) { u, v in
            Vertex([u - 0.5, 0, v - 0.5], [0, 1, 0])
        }
        }
    }

    /// A square pyramid whose base matches the top of a box of the same width.
    private static func pyramid() -> Self {
        let corners: [SIMD3<Float>] = [
            [-0.5, 0, 0.5], [0.5, 0, 0.5], [0.5, 0, -0.5], [-0.5, 0, -0.5],
        ]
        let apex: SIMD3<Float> = [0, 1, 0]
        return corners.indices.flatMap { index -> [Vertex] in
            let a = corners[index], b = corners[(index + 1) % corners.count]
            let normal = normalize(cross(b - a, apex - a))
            return [Vertex(a, normal), Vertex(b, normal), Vertex(apex, normal)]
        }
    }

    /// A puffed heart one unit wide: the flat outline, drawn in toward the middle as it
    /// bulges to the front and back.
    private static func heartPoint(_ u: Float, _ v: Float) -> Vertex {
        func position(_ u: Float, _ v: Float) -> SIMD3<Float> {
            let t = u * 2 * .pi
            let phi = (v - 0.5) * .pi
            let x = 16 * pow(sin(t), 3)
            let y = 13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)
            let swell = cos(phi)
            return [x / 32 * swell, (y + 2.5) / 32 * swell, sin(phi) * 0.24]
        }
        let here = position(u, v)
        let front: Float = v < 0.5 ? -1 : 1
        // At the middle of each face the slices meet, and the surface faces straight out.
        guard v > 0.001 && v < 0.999 else { return Vertex(here, [0, 0, front]) }
        let step: Float = 0.002
        let around = position(u + step, v) - position(u - step, v)
        let across = position(u, v + step) - position(u, v - step)
        var normal = cross(around, across)
        // The two sharp points of the outline have no direction of their own.
        if length_squared(normal) < 1e-12 { normal = here }
        normal = normalize(normal)
        return Vertex(here, dot(normal, here) < 0 ? -normal : normal)
    }

    /// A box with its edges and corners well rounded off.
    private static func roundedPoint(_ u: Float, _ v: Float) -> Vertex {
        let theta = v * .pi
        let phi = u * 2 * .pi
        /// Raising to a small power pushes a ball out toward the faces of a box.
        func bent(_ power: Float) -> SIMD3<Float> {
            func raise(_ value: Float) -> Float { copysign(pow(abs(value), power), value) }
            return [raise(sin(theta)) * raise(cos(phi)), raise(cos(theta)),
                    raise(sin(theta)) * raise(sin(phi))]
        }
        let round: Float = 0.3
        return Vertex(bent(round) * 0.5, normalize(bent(2 - round)))
    }

    private static func surface(
        slices: Int, stacks: Int, _ point: (Float, Float) -> Vertex
    ) -> Self {
        var result: Self = []
        for stack in 0..<stacks {
            for slice in 0..<slices {
                let u0 = Float(slice) / Float(slices), u1 = Float(slice + 1) / Float(slices)
                let v0 = Float(stack) / Float(stacks), v1 = Float(stack + 1) / Float(stacks)
                result += [point(u0, v0), point(u1, v0), point(u1, v1),
                           point(u0, v0), point(u1, v1), point(u0, v1)]
            }
        }
        return result
    }

    private static func box() -> Self {
        let normals: [SIMD3<Float>] = [
            [1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1],
        ]
        return normals.flatMap { n -> [Vertex] in
            let a: SIMD3<Float> = abs(n.y) > 0 ? [1, 0, 0] : [0, 1, 0]
            let b = cross(n, a)
            let corners = [(-1, -1), (1, -1), (1, 1), (-1, -1), (1, 1), (-1, 1)]
            return corners.map { s, t in
                Vertex((n + a * Float(s) + b * Float(t)) * 0.5, n)
            }
        }
    }
}
