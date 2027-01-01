extension SceneLayout {
    /// A heavy brown bear with a pale muzzle and round ears.
    mutating func addBear(stride: Float) {
        let fur: SIMD3<Float> = [0.2, 0.09, 0.035]
        add(.sphere, at: [0, 1.7, 0], size: [3.2, 2, 1.8], color: fur)
        add(.sphere, at: [0.7, 2.05, 0], size: [1.7, 1.8, 1.7], color: fur)
        add(.sphere, at: [1.85, 2.4, 0], size: [1.3, 1.2, 1.2], color: fur)
        add(.sphere, at: [2.5, 2.2, 0], size: [0.75, 0.55, 0.65], color: [0.5, 0.33, 0.18])
        add(.sphere, at: [2.88, 2.3, 0], size: [0.22, 0.2, 0.25], color: [0.02, 0.01, 0.01])
        for side in [-0.45, 0.45] as [Float] {
            add(.sphere, at: [1.65, 3.05, side], size: [0.45, 0.5, 0.35], color: fur)
            add(.sphere, at: [2.38, 2.62, side * 0.65], size: [0.13, 0.13, 0.13],
                color: [0.01, 0.005, 0.005])
        }
        add(.sphere, at: [-1.65, 1.95, 0], size: [0.45, 0.45, 0.45], color: fur)
        legs(x: 1, z: 0.6, height: 1.2, width: 0.6, color: fur, stride: stride)
    }
}
