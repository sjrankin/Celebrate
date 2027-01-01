import simd

extension SceneLayout {
    /// A traffic light at each corner of the crossing, facing the avenue and the cross
    /// street.
    mutating func addSignals(time: Float) {
        let dark: SIMD3<Float> = [0.04, 0.045, 0.05]
        let lamps: [(signal: TrafficSignal, color: SIMD3<Float>)] = [
            (.red, [1.5, 0.04, 0.02]), (.yellow, [1.4, 0.8, 0.02]), (.green, [0.03, 1.3, 0.3]),
        ]
        for x in [-12, 12] as [Float] {
            for z in [-1.8, -14.4] as [Float] {
                add(.cylinder, at: [x, 0, z], size: [0.3, 4.2, 0.3], color: dark)
                add(.box, at: [x, 5.1, z], size: [1, 2.4, 1], color: dark)
                for (row, lamp) in lamps.enumerated() {
                    let y = 5.85 - Float(row) * 0.75
                    // The face toward the viewer governs the avenue; the face toward the
                    // road's middle, the cross street.
                    let faces: [(offset: SIMD3<Float>, isCross: Bool)] = [
                        ([0, 0, 0.5], false), ([0, 0, -0.5], false),
                        ([x < 0 ? -0.5 : 0.5, 0, 0], true),
                    ]
                    for face in faces {
                        let isLit = TrafficSignal(isCross: face.isCross, time: time)
                            == lamp.signal
                        add(.sphere, at: SIMD3<Float>(x, y, z) + face.offset,
                            size: [0.55, 0.55, 0.55],
                            color: isLit ? lamp.color : lamp.color * 0.05,
                            material: isLit ? .glow : .matte)
                    }
                }
            }
        }
    }
}
