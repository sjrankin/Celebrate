import simd

/// The sort of windmill that pumps water on a farm.
extension SceneLayout {
    static let windmillHeight: Float = 17

    /// A straight bar between any two points.
    mutating func strut(
        from start: SIMD3<Float>, to end: SIMD3<Float>, width: Float, color: SIMD3<Float>
    ) {
        let step = end - start
        let level = simd_length(SIMD2(step.x, step.z))
        add(.box, at: (start + end) / 2, size: [width, simd_length(step), width], color: color,
            turn: atan2(step.z, -step.x), lean: atan2(level, step.y))
    }

    /// The tower, gearbox, and tail. `moving` adds the wheel.
    mutating func windmill(at base: SIMD3<Float>) {
        let timber: SIMD3<Float> = [0.36, 0.3, 0.24]
        let steel: SIMD3<Float> = [0.55, 0.57, 0.62]
        let top = Self.windmillHeight - 0.6
        /// A corner of the tapering tower at a given fraction of its height.
        func corner(_ index: Int, _ fraction: Float) -> SIMD3<Float> {
            let signs: [SIMD2<Float>] = [[-1, 1], [1, 1], [1, -1], [-1, -1]]
            let half = 3 - 2.4 * fraction
            let sign = signs[index % 4]
            return base + [sign.x * half, top * fraction, sign.y * half]
        }
        for side in 0..<4 {
            strut(from: corner(side, 0), to: corner(side, 1), width: 0.3, color: timber)
            // Rails and crossed braces up each face.
            for level in 0..<4 {
                let low = Float(level) / 4, high = Float(level + 1) / 4
                strut(from: corner(side, high), to: corner(side + 1, high), width: 0.16,
                      color: timber)
                strut(from: corner(side, low), to: corner(side + 1, high), width: 0.09,
                      color: steel)
                strut(from: corner(side + 1, low), to: corner(side, high), width: 0.09,
                      color: steel)
            }
        }
        let hub = base + [0, Self.windmillHeight, 1.6]
        add(.box, at: base + [0, top + 0.15, 0], size: [2.2, 0.25, 2.2], color: timber)
        add(.rounded, at: base + [0, Self.windmillHeight, 0.3], size: [1, 1, 2], color: steel)
        strut(from: base + [0, Self.windmillHeight, 0], to: hub, width: 0.25, color: steel)
        // The tail swings out to one side, where it can be seen past the wheel.
        let fin = base + [6.4, Self.windmillHeight, -2.6]
        strut(from: base + [0, Self.windmillHeight, -0.4], to: fin, width: 0.18, color: steel)
        add(.box, at: fin + [0.6, 0, -0.25], size: [2.6, 1.9, 0.12], color: [0.6, 0.08, 0.05],
            turn: 0.38)
        windmillHub = hub
    }

    /// The wheel of blades, turning slowly.
    mutating func addWheel(at hub: SIMD3<Float>, time: Float) {
        let tin: SIMD3<Float> = [0.68, 0.7, 0.76]
        let iron: SIMD3<Float> = [0.35, 0.36, 0.4]
        let turned = time * 0.4
        add(.sphere, at: hub, size: [1, 1, 0.9], color: iron)
        /// A point on the wheel.
        func point(_ angle: Float, _ radius: Float) -> SIMD3<Float> {
            hub + [-sin(angle) * radius, cos(angle) * radius, 0]
        }
        let count = 18
        for blade in 0..<count {
            let angle = Float(blade) / Float(count) * 2 * .pi + turned
            // Each blade widens toward its tip.
            add(.box, at: point(angle, 2.3), size: [0.45, 1.6, 0.07], color: tin, lean: angle)
            add(.box, at: point(angle, 3.65), size: [0.85, 1.3, 0.07], color: tin, lean: angle)
            let next = angle + 2 * .pi / Float(count)
            for radius in [1.7, 4] as [Float] {
                strut(from: point(angle, radius) + [0, 0, 0.08],
                      to: point(next, radius) + [0, 0, 0.08], width: 0.09, color: iron)
            }
            if blade % 3 == 0 {
                strut(from: hub, to: point(angle, 4), width: 0.14, color: iron)
            }
        }
    }
}
