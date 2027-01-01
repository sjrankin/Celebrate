import simd

extension SceneLayout {
    /// A rounded arm or leg from one point to another, both about the same distance in z.
    mutating func bone(
        from start: SIMD3<Float>, to end: SIMD3<Float>, width: Float, color: SIMD3<Float>
    ) {
        let step = end - start
        add(.sphere, at: (start + end) / 2,
            size: [width, simd_length(SIMD2(step.x, step.y)) + width * 0.6, width],
            color: color, lean: atan2(-step.x, step.y))
    }

    /// A head with hair and eyes, looking along +x, tipped back by `gaze`.
    mutating func head(at center: SIMD3<Float>, hair: SIMD3<Float>, gaze: Float = 0) {
        var part = SceneLayout(atmosphere: .none, seed: 0)
        part.add(.sphere, at: [0, 0, 0], size: [0.75, 0.8, 0.75], color: [0.85, 0.6, 0.45])
        part.add(.sphere, at: [-0.1, 0.13, 0], size: [0.8, 0.72, 0.82], color: hair)
        for side in [-0.14, 0.14] as [Float] {
            part.add(.sphere, at: [0.36, 0, side], size: [0.07, 0.11, 0.09],
                     color: [0.03, 0.02, 0.02])
        }
        add(part, moved: .placed(at: center, size: [1, 1, 1], lean: gaze))
    }
}
