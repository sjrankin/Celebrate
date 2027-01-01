import simd

extension SceneLayout {
    static let marcherCount = 12
    /// Those who carry sparklers rather than an instrument.
    static let sparklerCarriers = [2, 5]
    /// Where a carrier's sparkler burns, measured from their feet facing +x.
    static let sparklerTip: SIMD3<Float> = [0.35, 4.1, 0.8]
    static let marcherSize: Float = 1.15

    /// Where a marcher is on the long, narrow ring they march round, and which way it faces.
    static func marcher(_ index: Int, time: Float) -> (position: SIMD3<Float>, turn: Float) {
        let half: Float = 12.5
        let radius: Float = 0.75
        let straight = half * 2
        let bend = radius * .pi
        let around = (straight + bend) * 2
        var along = (time * 1.5 + Float(index) / Float(marcherCount) * around)
            .truncatingRemainder(dividingBy: around)
        let middle: Float = -37.1
        // Along the front toward +x, round the end, back along the rear, and round again.
        if along < straight {
            return ([along - half, 0.8, middle + radius], 0)
        }
        along -= straight
        if along < bend {
            let angle = along / radius
            return ([half + sin(angle) * radius, 0.8, middle + cos(angle) * radius], angle)
        }
        along -= bend
        if along < straight {
            return ([half - along, 0.8, middle - radius], .pi)
        }
        let angle = (along - straight) / radius
        return ([-half - sin(angle) * radius, 0.8, middle - cos(angle) * radius], .pi + angle)
    }

    /// Drummers and fifers in blue coats and three-cornered hats, marching in step.
    mutating func addMarchers(time: Float) {
        for index in 0..<Self.marcherCount {
            var part = SceneLayout(atmosphere: .none, seed: 0)
            let coat: SIMD3<Float> = [0.06, 0.14, 0.6]
            let breeches: SIMD3<Float> = [0.8, 0.8, 0.82]
            let stride = sin(time * 5)
            for side in [-1, 1] as [Float] {
                let foot = SIMD3<Float>(stride * side * 0.5, 0.15 + max(0, stride * side) * 0.2,
                                        side * 0.22)
                part.bone(from: [0, 1.2, side * 0.22], to: foot, width: 0.3, color: breeches)
            }
            part.add(.sphere, at: [0, 1.8, 0], size: [0.75, 1.35, 0.9], color: coat)
            part.head(at: [0, 2.75, 0], hair: [0.75, 0.75, 0.75])
            part.add(.cone, at: [0, 3, 0], size: [1.2, 0.5, 1.2], color: [0.03, 0.03, 0.04],
                     turn: .pi / 6)
            let hasSparkler = Self.sparklerCarriers.contains(index)
            let isDrummer = !hasSparkler && index % 2 == 0
            for side in [-1, 1] as [Float] {
                if hasSparkler {
                    // One arm swings; the other holds the sparkler aloft.
                    let hand: SIMD3<Float> = side > 0
                        ? [0.35, 3.15, 0.8] : [-stride * 0.4, 1.35, -0.65]
                    part.bone(from: [0, 2.2, side * 0.45], to: hand, width: 0.25, color: coat)
                    if side > 0 {
                        part.bone(from: hand, to: Self.sparklerTip, width: 0.09,
                                  color: [0.6, 0.55, 0.5])
                    }
                    continue
                }
                let beat = isDrummer ? max(0, sin(time * 10) * side) * 0.4 : 0
                let hand: SIMD3<Float> = isDrummer
                    ? [0.6, 1.75 + beat, side * 0.3] : [0.5, 2.5, side * 0.35 + 0.2]
                part.bone(from: [0, 2.2, side * 0.45], to: hand, width: 0.25, color: coat)
                if isDrummer {
                    part.bone(from: hand, to: hand + [0.35, -0.25, -side * 0.15], width: 0.09,
                              color: [0.75, 0.55, 0.3])
                }
            }
            if isDrummer {
                part.add(.cylinder, at: [0.8, 0.95, 0], size: [0.95, 0.65, 0.95],
                         color: [0.75, 0.04, 0.05])
                part.add(.cylinder, at: [0.8, 1.6, 0], size: [0.98, 0.1, 0.98],
                         color: [0.9, 0.88, 0.8])
            } else if !hasSparkler {
                // A fife, held out to one side.
                part.add(.box, at: [0.5, 2.55, 0.45], size: [0.12, 0.12, 1.4],
                         color: [0.85, 0.65, 0.35])
            }
            let place = Self.marcher(index, time: time)
            add(part, moved: .placed(at: place.position, size: SIMD3(repeating: Self.marcherSize),
                                     turn: place.turn))
        }
    }
}
