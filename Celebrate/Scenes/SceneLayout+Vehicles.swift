import simd

extension SceneLayout {
    /// Adds a car or bus.
    mutating func add(_ vehicle: Vehicle, time: Float) {
        var part = SceneLayout(atmosphere: .none, seed: 0)
        let glass: SIMD3<Float> = [0.35, 0.5, 0.65]
        let white: SIMD3<Float> = [0.85, 0.86, 0.9]
        let length = vehicle.length
        if vehicle.isBus {
            part.add(.rounded, at: [0, 1.75, 0], size: [length, 2.5, 2.1], color: vehicle.color)
            part.add(.rounded, at: [0.05, 2.2, 0], size: [length - 0.4, 0.85, 2.14],
                     color: glass, material: .glow)
        } else {
            part.add(.rounded, at: [0, 0.95, 0], size: [length, 0.85, 1.95],
                     color: vehicle.color)
            // A domed cabin with its windows let into it.
            part.add(.sphere, at: [-0.3, 1.3, 0], size: [2.6, 1.5, 1.75],
                     color: vehicle.isPolice ? white : vehicle.color)
            for x in [-0.82, 0.22] as [Float] {
                part.add(.sphere, at: [x, 1.55, 0], size: [0.95, 0.68, 1.74], color: glass * 0.5)
            }
        }
        for x in [-0.31, 0.31] as [Float] {
            for z in [-0.94, 0.94] as [Float] {
                part.add(.sphere, at: [x * length, 0.5, z], size: [1, 1, 0.42],
                         color: [0.02, 0.02, 0.025])
                part.add(.sphere, at: [x * length, 0.5, z * 1.2], size: [0.4, 0.4, 0.14],
                         color: [0.5, 0.52, 0.56])
            }
        }
        if vehicle.isPolice {
            part.add(.rounded, at: [-0.25, 0.98, 0], size: [1.7, 0.7, 2], color: white)
            // Red and blue take turns.
            let isRed = Int(time * 5) % 2 == 0
            part.add(.sphere, at: [-0.3, 2.15, -0.38], size: [0.5, 0.4, 0.6],
                     color: isRed ? [1.6, 0.03, 0.02] : [0.25, 0.01, 0.01], material: .glow)
            part.add(.sphere, at: [-0.3, 2.15, 0.38], size: [0.5, 0.4, 0.6],
                     color: isRed ? [0.01, 0.03, 0.25] : [0.04, 0.2, 1.8], material: .glow)
        }
        let isParked = vehicle.isParked
        for z in [-0.6, 0.6] as [Float] {
            part.add(.sphere, at: [length / 2 - 0.04, 0.98, z], size: [0.2, 0.28, 0.36],
                     color: isParked ? [0.5, 0.5, 0.55] : [1.0, 0.95, 0.75],
                     material: isParked ? .matte : .glow)
            part.add(.sphere, at: [-length / 2 + 0.04, 0.98, z], size: [0.16, 0.24, 0.32],
                     color: isParked ? [0.25, 0.02, 0.02] : [0.9, 0.04, 0.02],
                     material: isParked ? .matte : .glow)
        }
        add(part, moved: .placed(at: vehicle.position, size: [1, 1, 1], turn: vehicle.turn))
    }
}
