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
        case .ground: surface(slices: 1, stacks: 1) { u, v in
            Vertex([u - 0.5, 0, v - 0.5], [0, 1, 0])
        }
        }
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
