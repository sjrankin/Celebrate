import simd

extension SceneLayout {
    /// Seconds for the lamp to turn once around.
    static let lighthouseTurn: Float = 9

    /// Where the lamp sits above the foot of the tower.
    static let lampOffset: SIMD3<Float> = [0, 13.1, 0]

    /// A banded tower on a rocky islet. `moving` builds it, only in views wide enough to
    /// have room for it, and lights and turns its lamp.
    mutating func addLighthouse(at base: SIMD3<Float>) {
        let rock: SIMD3<Float> = [0.09, 0.09, 0.11]
        add(.sphere, at: base, size: [9, 2.6, 6], color: rock)
        add(.sphere, at: base + [2.6, 0.5, 1.4], size: [3.6, 2, 3], color: rock * 1.3)
        add(.sphere, at: base + [-3, 0.2, 0.8], size: [3, 1.6, 2.6], color: rock * 0.8)

        // Red and white bands, each a little narrower than the one below.
        for band in 0..<5 {
            let width = 3.2 - Float(band) * 0.32
            add(.cylinder, at: base + [0, 1 + Float(band) * 2.2, 0], size: [width, 2.2, width],
                color: band.isMultiple(of: 2) ? [0.7, 0.05, 0.04] : [0.82, 0.82, 0.85])
        }
        let gallery: SIMD3<Float> = [0.08, 0.08, 0.1]
        add(.cylinder, at: base + [0, 12, 0], size: [2.5, 0.35, 2.5], color: gallery)
        add(.sphere, at: base + [0, 13.1, 0], size: [1.5, 1.6, 1.5], color: [1.0, 0.82, 0.2],
            material: .glow)
        add(.cone, at: base + [0, 13.8, 0], size: [2.3, 1.5, 2.3], color: [0.5, 0.05, 0.04])
        add(.box, at: base + [0, 2.3, 1.55], size: [1.1, 2.3, 0.2], color: gallery)
    }
}

extension MovingContent {
    /// The beam from a lighthouse lamp, where it has turned to, and the light it throws.
    mutating func addBeam(from lamp: SIMD3<Float>, time: Float) {
        let angle = time / SceneLayout.lighthouseTurn * 2 * .pi
        let outward = SIMD3<Float>(cos(angle), 0, -sin(angle))
        // Cones one inside another, each soft at its edges, make a hazy shaft that is
        // thickest along the middle.
        for (length, width) in [(52, 12), (44, 7), (30, 3)] as [(Float, Float)] {
            beams.append(MeshInstance(
                // A cone's point is at its top, which is laid over to rest on the lamp.
                model: .placed(at: lamp + outward * length, size: [width, length, width],
                               turn: angle, lean: .pi / 2),
                color: [1.0, 0.76, 0.16, 1], options: [Material.glow.rawValue, 0, 0, 0]
            ))
        }
        spot = SpotLight(position: lamp, direction: outward, color: [1.0, 0.74, 0.2])
        // The lamp flares as it swings past the viewer, and its glare shows in the water.
        let facing = max(0, outward.z)
        let flare = 0.6 + 2.4 * pow(facing, 12)
        sprites.append(Sprite(at: lamp + [0, 0, 1], radius: 0.7 + flare * 0.45,
                              color: SIMD3<Float>(1.0, 0.75, 0.15) * flare))
        lights.append(PointLight(
            at: lamp + outward * 12 - [0, 9, 0], color: [1.3, 0.95, 0.15], reach: 7
        ))
    }
}
