import simd

extension SceneLayout {
    private static let stone: SIMD3<Float> = [0.8, 0.8, 0.82]
    private static let lamplight: SIMD3<Float> = [0.95, 0.72, 0.3]

    /// The Capitol: two wings and a columned middle under a tall dome.
    mutating func capitol(at base: SIMD3<Float>) {
        add(.box, at: base + [0, 1.9, 0], size: [17, 3.8, 3], color: Self.stone)
        add(.box, at: base + [0, 2.7, 0.3], size: [7, 5.4, 3.2], color: Self.stone)
        add(.pyramid, at: base + [0, 5.4, 0.3], size: [7.4, 1.3, 3.4], color: Self.stone)
        colonnade(at: base + [0, 0.4, 2.2], count: 7, spacing: 1, height: 4.4)
        windows(at: base + [0, 1.9, 1.55], offsets: [-7.5, -6, -4.5, 4.5, 6, 7.5])
        add(.cylinder, at: base + [0, 5.4, -0.5], size: [5, 3, 5], color: Self.stone)
        add(.sphere, at: base + [0, 8.4, -0.5], size: [4.6, 5.6, 4.6], color: Self.stone)
        add(.cylinder, at: base + [0, 11, -0.5], size: [1.2, 1.4, 1.2], color: Self.stone)
        add(.sphere, at: base + [0, 12.9, -0.5], size: [0.6, 1.1, 0.6],
            color: [0.35, 0.28, 0.15])
    }

    /// The White House: a long, low front with a porch of columns.
    mutating func whiteHouse(at base: SIMD3<Float>) {
        add(.box, at: base + [0, 2.8, 0], size: [15, 5.6, 3], color: Self.stone)
        add(.box, at: base + [0, 5.8, 0], size: [15.6, 0.45, 3.4], color: Self.stone)
        colonnade(at: base + [0, 0.4, 2.3], count: 4, spacing: 1.6, height: 5)
        add(.box, at: base + [0, 5.6, 2], size: [6, 0.5, 1.4], color: Self.stone)
        add(.pyramid, at: base + [0, 5.85, 2], size: [6.4, 1.8, 1.4], color: Self.stone)
        windows(at: base + [0, 1.8, 1.55], offsets: [-6.4, -4.8, -3.4, 3.4, 4.8, 6.4])
        windows(at: base + [0, 4.1, 1.55], offsets: [-6.4, -4.8, -3.4, 3.4, 4.8, 6.4])
        add(.cylinder, at: base + [0, 6, -0.5], size: [0.15, 3, 0.15], color: Self.stone)
        // The Stars and Stripes.
        for stripe in 0..<7 {
            add(.box, at: base + [1.25, 8.93 - Float(stripe) * 0.18, -0.5],
                size: [2.3, 0.18, 0.08],
                color: stripe.isMultiple(of: 2) ? [0.8, 0.03, 0.06] : [0.9, 0.9, 0.92])
        }
        add(.box, at: base + [0.6, 8.66, -0.48], size: [1, 0.72, 0.1], color: [0.03, 0.1, 0.55])
    }

    private mutating func colonnade(
        at base: SIMD3<Float>, count: Int, spacing: Float, height: Float
    ) {
        for index in 0..<count {
            let x = (Float(index) - Float(count - 1) / 2) * spacing
            add(.cylinder, at: base + [x, 0, 0], size: [0.4, height, 0.4], color: [0.9, 0.9, 0.92])
        }
    }

    private mutating func windows(at center: SIMD3<Float>, offsets: [Float]) {
        for x in offsets {
            add(.box, at: center + [x, 0, 0], size: [0.6, 1.1, 0.08], color: Self.lamplight,
                material: .glow)
        }
    }
}
