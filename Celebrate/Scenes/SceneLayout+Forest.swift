import simd

extension SceneLayout {
    /// A moonlit clearing with a campfire, deep among tall trees.
    static func forest() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.006, 0.016, 0.05], skyHorizon: [0.06, 0.18, 0.2],
            moonDirection: [0.42, 0.36, -0.83], ambient: [0.16, 0.24, 0.26]
        ), seed: 7)
        scene.ground([0.04, 0.1, 0.05])
        let greens: [SIMD3<Float>] = [[0.04, 0.2, 0.08], [0.08, 0.26, 0.1], [0.03, 0.15, 0.1]]
        /// Bigfoot's path, and broad gaps in front of it to see it through.
        func hidesBigfoot(_ x: Float, _ z: Float) -> Bool {
            z > -24 && z < 14 && abs(Int((x + 60) / 8)) % 2 == 0
        }
        scene.cryptid = Cryptid(species: .bigfoot, depth: -20)
        // Crowns near enough to see a bird on.
        var crowns: [SIMD3<Float>] = []
        func isInView(_ x: Float, _ z: Float) -> Bool { abs(x) < 32 && z > -30 && z < 8 }
        for index in 0..<260 {
            let x = scene.random.float(-70...70)
            let z = scene.random.float(-55...18)
            // The clearing, and a path to it from the viewer.
            if (x * x / 320 + z * z / 200 < 1) || (abs(x) < 9 && z > 0) { continue }
            if hidesBigfoot(x, z) { continue }
            let height = scene.random.float(5...12)
            if index.isMultiple(of: 2) {
                scene.leafyTree(at: [x, 0, z], height: height * 0.8, colors: greens)
                if isInView(x, z) { crowns.append([x, height * 0.8, z]) }
            } else {
                scene.pine(at: [x, 0, z], height: height, snow: false)
                if isInView(x, z) { crowns.append([x, height - 0.2, z]) }
            }
        }
        // More broad-leaved trees among the pines, at the edges of the clearing and beyond.
        var planted = 0
        while planted < 90 {
            let x = scene.random.float(-60...60)
            let z = scene.random.float(-48...16)
            if (x * x / 340 + z * z / 220 < 1) || (abs(x) < 10 && z > 0) { continue }
            if hidesBigfoot(x, z) { continue }
            let height = scene.random.float(6...10)
            scene.leafyTree(at: [x, 0, z], height: height, colors: greens)
            if isInView(x, z) { crowns.append([x, height, z]) }
            planted += 1
        }
        // Bears and foxes about the clearing, keeping clear of the fire.
        for spot in [[-12, -2], [11, -6]] as [SIMD2<Float>] {
            scene.animals.append(Animal(species: .bear, home: [spot.x, 0, spot.y], size: 1.2))
        }
        for spot in [[-9, 8], [11, 7], [2, -10]] as [SIMD2<Float>] {
            scene.animals.append(Animal(species: .fox, home: [spot.x, 0, spot.y], size: 0.85))
        }
        // Owls sit on bare branches at the edge of the clearing, where they can be seen.
        var roosts: [SIMD3<Float>] = []
        for x in [-22, -17, 16, 23] as [Float] {
            let z: Float = abs(x) > 20 ? 2 : -8
            scene.add(.cylinder, at: [x, 0, z], size: [0.7, 6.5, 0.7], color: [0.2, 0.13, 0.09])
            scene.add(.box, at: [x, 5, z + 0.8], size: [2.2, 0.3, 0.5], color: [0.2, 0.13, 0.09])
            roosts.append([x, 5.15, z + 0.8])
        }
        for (index, spot) in roosts.enumerated() {
            scene.birds.append(Bird(
                kind: .owl, color: index.isMultiple(of: 2) ? [0.3, 0.18, 0.08] : [0.4, 0.34, 0.26],
                perches: [spot, roosts[(index + 2) % roosts.count]], floor: []
            ))
        }
        // Songbirds: some keep to the trees, and some come down to the floor of the clearing.
        let floor: [SIMD3<Float>] = [
            [-12, 0, 8], [-7, 0, 11], [7, 0, 10], [12, 0, 6], [-15, 0, 3], [15, 0, 1],
            [-5, 0, -8], [6, 0, -9],
        ]
        let plumage: [SIMD3<Float>] = [
            [0.85, 0.05, 0.03], [0.08, 0.3, 0.9], [1.0, 0.75, 0.03], [0.55, 0.32, 0.14],
            [0.85, 0.85, 0.9],
        ]
        for index in 0..<16 {
            scene.birds.append(Bird(
                kind: .songbird, color: plumage[index % plumage.count], perches: crowns,
                floor: index % 2 == 0 ? floor : []
            ))
        }
        // Campfire.
        for index in 0..<10 {
            let angle = Float(index) / 10 * 2 * .pi
            scene.add(.sphere, at: [cos(angle) * 1.8, 0.2, 2 + sin(angle) * 1.8],
                      size: [0.8, 0.6, 0.8], color: [0.3, 0.3, 0.32])
        }
        scene.add(.cone, at: [0, 0.2, 2], size: [1.8, 2.8, 1.8], color: [1.0, 0.35, 0.03],
                  material: .twinkle)
        scene.add(.cone, at: [0, 0.2, 2.4], size: [1, 1.8, 1], color: [1.0, 0.7, 0.1],
                  material: .glow)
        for turn in [0.5, 2.6] as [Float] {
            scene.add(.cylinder, at: [0, 0.35, 2], size: [0.45, 3, 0.45],
                      color: [0.2, 0.1, 0.05], turn: turn, lean: .pi / 2)
        }
        scene.lights.append(PointLight(at: [0, 2.5, 3], color: [1.4, 0.6, 0.15], reach: 7))
        return scene
    }
}
