import simd

extension SceneLayout {
    /// Blossom viewing: picnic mats under cherry trees, strung with paper lanterns.
    static func hanami() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.008, 0.016, 0.075], skyHorizon: [0.16, 0.14, 0.32],
            moonDirection: [0.3, 0.4, -0.87], ambient: [0.3, 0.26, 0.38]
        ), seed: 15)
        scene.ground([0.09, 0.16, 0.08])
        let blossoms: [SIMD3<Float>] = [[1.0, 0.62, 0.76], [1.0, 0.8, 0.86], [0.96, 0.5, 0.68]]
        for (row, z) in ([-6, -17, -30, -41] as [Float]).enumerated() {
            for index in -5...5 {
                let x = Float(index) * 11 + Float(row % 2) * 5.5 + scene.random.float(-2...2)
                if row == 0 && abs(x) < 15 { continue }
                scene.cherryTree(at: [x, 0, z + scene.random.float(-2...2)],
                                 height: scene.random.float(7...10.5), colors: blossoms)
            }
        }
        // Nearer trees framing the picnic.
        for spot in [[-27, 3], [27, 2], [-33, 14], [34, 15], [-19, -9], [19, -10]]
            as [SIMD2<Float>] {
            scene.cherryTree(at: [spot.x, 0, spot.y], height: scene.random.float(8...10),
                             colors: blossoms)
        }
        // Picnic mats with lunch boxes.
        let mats: [SIMD3<Float>] = [[0.1, 0.25, 0.65], [0.65, 0.08, 0.08], [0.12, 0.4, 0.25]]
        let spots: [SIMD2<Float>] = [[-15, 6], [-6, 0], [6, 8], [15, 1], [-4, 14], [23, 9]]
        for (index, spot) in spots.enumerated() {
            let turn = scene.random.float(-0.5...0.5)
            scene.add(.box, at: [spot.x, 0.08, spot.y], size: [6, 0.14, 4.5],
                      color: mats[index % mats.count], turn: turn)
            for offset in [-1.1, 0.3, 1.5] as [Float] {
                scene.add(.box, at: [spot.x + offset, 0.4, spot.y + offset * 0.3],
                          size: [0.9, 0.5, 0.9], color: [0.12, 0.03, 0.03], turn: turn)
                scene.add(.sphere, at: [spot.x + offset, 0.72, spot.y + offset * 0.3],
                          size: [0.55, 0.35, 0.55], color: [0.95, 0.85, 0.7])
            }
        }
        // Friends on every mat: eating, drinking sake, or gazing at the blossoms and
        // fireworks.
        let coats: [SIMD3<Float>] = [
            [0.8, 0.12, 0.1], [0.1, 0.3, 0.75], [0.85, 0.6, 0.08], [0.85, 0.35, 0.55],
            [0.12, 0.5, 0.3], [0.75, 0.75, 0.8],
        ]
        // Where each sits on the mat, and which way they face.
        let seats: [(spot: SIMD2<Float>, turn: Float)] = [
            ([-2.4, -0.7], -0.35), ([0, -1.6], -1.7), ([2.4, -0.5], -2.8),
        ]
        for (index, spot) in spots.enumerated() {
            for (place, seat) in seats.enumerated() {
                let number = index * seats.count + place
                scene.picnickers.append(Picnicker(
                    position: [spot.x + seat.spot.x, 0.15, spot.y + seat.spot.y],
                    turn: seat.turn, coat: coats[(number * 5 + index) % coats.count],
                    activity: Picnicker.Activity.allCases[(index + place) % 3]
                ))
            }
            // A flask of sake beside the food.
            scene.sakeFlask(at: [spot.x + 2, 0.15, spot.y + 1.2])
        }

        scene.hasPlayingChildren = true

        // Rows of lanterns on cords.
        for side in [-1, 1] as [Float] {
            for z in [-4, 4, 12] as [Float] {
                scene.post(at: [side * 20, 0, z], height: 6)
            }
            for index in 0..<9 {
                scene.lantern(at: [side * 20, 5 - sin(Float(index % 4) / 4 * .pi) * 0.5,
                                   -4 + Float(index) * 2],
                              color: index.isMultiple(of: 2) ? [1.0, 0.3, 0.22] : [1.0, 0.82, 0.62],
                              lit: index % 3 == 1)
            }
        }
        // A red gate at the end of the path.
        let red: SIMD3<Float> = [0.75, 0.1, 0.05]
        for x in [-4.5, 4.5] as [Float] {
            scene.add(.cylinder, at: [x, 0, -22], size: [1, 9, 1], color: red)
        }
        scene.add(.box, at: [0, 9.3, -22], size: [13.5, 0.9, 1.3], color: red)
        scene.add(.box, at: [0, 7.4, -22], size: [10.5, 0.6, 0.8], color: red)
        scene.lights.append(PointLight(at: [0, 5, -18], color: [1.0, 0.55, 0.4], reach: 6))
        return scene
    }

    private mutating func sakeFlask(at base: SIMD3<Float>) {
        let glaze: SIMD3<Float> = [0.85, 0.86, 0.9]
        add(.sphere, at: base + [0, 0.45, 0], size: [0.75, 0.9, 0.75], color: glaze)
        add(.cylinder, at: base + [0, 0.75, 0], size: [0.28, 0.5, 0.28], color: glaze)
        add(.cylinder, at: base + [0, 0.35, 0], size: [0.77, 0.18, 0.77],
            color: [0.06, 0.15, 0.5])
    }

    /// A blossoming tree that sheds petals from the underside of its crown.
    private mutating func cherryTree(
        at base: SIMD3<Float>, height: Float, colors: [SIMD3<Float>]
    ) {
        leafyTree(at: base, height: height, colors: colors)
        petalSources.append(base + [0, height * 0.52, 0])
    }
}
