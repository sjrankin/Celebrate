import simd

/// Objects shared by several scenes.
extension SceneLayout {
    mutating func ground(_ color: SIMD3<Float>, material: Material = .matte) {
        add(.ground, at: [0, 0, 0], size: [400, 1, 400], color: color, material: material)
        if material == .water { hasWater = true }
    }

    mutating func pine(at base: SIMD3<Float>, height: Float, snow: Bool) {
        add(.cylinder, at: base, size: [height * 0.08, height * 0.25, height * 0.08],
            color: [0.22, 0.13, 0.08])
        for tier in 0..<3 {
            let t = Float(tier)
            let width = height * (0.55 - t * 0.12)
            let y = height * (0.18 + t * 0.23)
            add(.cone, at: base + [0, y, 0], size: [width, height * 0.42, width],
                color: [0.05, 0.22, 0.13])
            if snow {
                add(.cone, at: base + [0, y + height * 0.2, 0],
                    size: [width * 0.56, height * 0.23, width * 0.56], color: [0.8, 0.85, 0.95])
            }
        }
    }

    /// A tree with a rounded crown made of overlapping balls.
    mutating func leafyTree(at base: SIMD3<Float>, height: Float, colors: [SIMD3<Float>]) {
        add(.cylinder, at: base, size: [height * 0.1, height * 0.55, height * 0.1],
            color: [0.24, 0.15, 0.1])
        for _ in 0..<14 {
            let offset = random.direction() * SIMD3(0.32, 0.2, 0.32) * height
            let size = height * random.float(0.22...0.36)
            let color = colors.randomElement(using: &random) ?? [0.5, 0.5, 0.5]
            add(.sphere, at: base + [0, height * 0.68, 0] + offset,
                size: [size, size * 0.8, size], color: color)
        }
    }

    /// A sagging line of small colored bulbs between two points.
    mutating func lights(from start: SIMD3<Float>, to end: SIMD3<Float>,
                         colors: [SIMD3<Float>], count: Int = 24) {
        for index in 0...count {
            let t = Float(index) / Float(count)
            let sag = SIMD3<Float>(0, sin(t * .pi) * 1.2, 0)
            add(.sphere, at: start + (end - start) * t - sag, size: [0.35, 0.35, 0.35],
                color: colors[index % colors.count], material: .twinkle)
        }
    }

    mutating func balloon(
        _ center: SIMD3<Float>, color: SIMD3<Float>, stringLength: Float, size: Float = 1
    ) {
        add(.sphere, at: center, size: SIMD3(2, 2.5, 2) * size, color: color)
        add(.cylinder, at: center - [0, stringLength + 1.2 * size, 0],
            size: [0.05, stringLength, 0.05], color: [0.6, 0.6, 0.65])
    }

    mutating func post(at base: SIMD3<Float>, height: Float) {
        add(.cylinder, at: base, size: [0.3, height, 0.3], color: [0.16, 0.11, 0.08])
    }

    mutating func lantern(at position: SIMD3<Float>, color: SIMD3<Float>, lit: Bool = true) {
        add(.sphere, at: position, size: [1.1, 1.4, 1.1], color: color, material: .glow)
        let cap: SIMD3<Float> = [0.1, 0.05, 0.05]
        add(.cylinder, at: position + [0, 0.62, 0], size: [0.6, 0.18, 0.6], color: cap)
        add(.cylinder, at: position - [0, 0.8, 0], size: [0.6, 0.18, 0.6], color: cap)
        if lit { lights.append(PointLight(at: position, color: color, reach: 4)) }
    }

    mutating func house(at base: SIMD3<Float>, size: SIMD3<Float>,
                        walls: SIMD3<Float>, roof: SIMD3<Float>, window: SIMD3<Float>) {
        add(.box, at: base + [0, size.y / 2, 0], size: size, color: walls)
        add(.cone, at: base + [0, size.y, 0], size: [size.x * 1.5, size.y * 0.7, size.z * 1.5],
            color: roof)
        for x in [-0.25, 0.25] as [Float] {
            add(.box, at: base + [x * size.x, size.y * 0.55, size.z / 2],
                size: [size.x * 0.18, size.y * 0.25, 0.1], color: window, material: .glow)
        }
        lights.append(PointLight(
            at: base + [0, size.y * 0.5, size.z / 2 + 1.5], color: window * 0.8, reach: 4
        ))
    }
}
