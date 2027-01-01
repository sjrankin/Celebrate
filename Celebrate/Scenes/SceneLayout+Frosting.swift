import simd

extension SceneLayout {
    /// Pipes a word round the front of an upright round cake, as lines of small beads.
    mutating func pipe(
        _ word: String, around center: SIMD3<Float>, radius: Float, baseline: Float,
        height: Float, color: SIMD3<Float>
    ) {
        let letters = word.compactMap { FrostingLetter.all[$0] }
        let gap = 0.24 * height
        let length = letters.reduce(-gap) { $0 + $1.width * height + gap }
        /// A point of the lettering, laid on the curve of the cake. Distances along the word
        /// are measured round it from the middle of the front.
        func onCake(_ along: Float, _ up: Float) -> SIMD3<Float> {
            let angle = along / radius
            return center + [sin(angle) * radius, baseline + up * height, cos(angle) * radius]
        }
        var start = -length / 2
        for letter in letters {
            for stroke in letter.strokes {
                for (from, to) in zip(stroke, stroke.dropFirst()) {
                    let beads = max(1, Int(distance(from, to) * height / 0.07))
                    for bead in 0...beads {
                        let point = simd_mix(from, to,
                                             SIMD2(repeating: Float(bead) / Float(beads)))
                        add(.sphere, at: onCake(start + point.x * height, point.y),
                            size: [0.24, 0.24, 0.24], color: color)
                    }
                }
            }
            start += letter.width * height + gap
        }
    }
}
