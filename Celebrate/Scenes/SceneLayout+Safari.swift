import simd

/// Animals of the open plain. Their heads are along +x.
extension SceneLayout {
    /// Bands hugging a rounded body of the given size, at offsets along it.
    mutating func addStripes(
        at center: SIMD3<Float>, body: SIMD3<Float>, color: SIMD3<Float>, offsets: [Float]
    ) {
        for x in offsets {
            // How far round the body reaches at this point along it.
            let fullness = max(0, 1 - pow(x / (body.x / 2), 2)).squareRoot()
            add(.sphere, at: center + [x, 0, 0],
                size: [body.x * 0.08, body.y * fullness + 0.05, body.z * fullness + 0.05],
                color: color)
        }
    }

    /// The body, head, and legs that the two big cats share.
    private mutating func addBigCat(stride: Float, fur: SIMD3<Float>) {
        let pale: SIMD3<Float> = [0.92, 0.85, 0.68]
        add(.sphere, at: [0, 1.5, 0], size: [2.9, 1.25, 1.15], color: fur)
        add(.sphere, at: [1.55, 2.15, 0], size: [1.1, 1.05, 1.05], color: fur)
        add(.sphere, at: [2.02, 1.97, 0], size: [0.55, 0.45, 0.65], color: pale)
        add(.sphere, at: [2.29, 2.06, 0], size: [0.16, 0.14, 0.24], color: [0.08, 0.03, 0.02])
        for side in [-0.34, 0.34] as [Float] {
            add(.sphere, at: [1.45, 2.72, side], size: [0.25, 0.36, 0.32], color: fur)
            add(.sphere, at: [2.04, 2.33, side * 0.65], size: [0.12, 0.13, 0.12],
                color: [0.02, 0.01, 0.0])
        }
        legs(x: 0.9, z: 0.36, height: 1.2, width: 0.34, color: fur, stride: stride)
    }

    mutating func addLion(stride: Float, hasMane: Bool) {
        let fur: SIMD3<Float> = [0.75, 0.48, 0.16]
        let tuft: SIMD3<Float> = [0.27, 0.12, 0.03]
        addBigCat(stride: stride, fur: fur)
        if hasMane {
            add(.sphere, at: [1.28, 2.15, 0], size: [1.15, 1.85, 1.75], color: tuft)
        }
        add(.sphere, at: [-1.65, 1.35, 0], size: [0.2, 1.45, 0.2], color: fur, lean: -0.7)
        add(.sphere, at: [-2.12, 0.85, 0], size: [0.34, 0.5, 0.34], color: tuft, lean: -0.7)
    }

    mutating func addTiger(stride: Float) {
        let fur: SIMD3<Float> = [0.9, 0.32, 0.02]
        let black: SIMD3<Float> = [0.02, 0.012, 0.01]
        addBigCat(stride: stride, fur: fur)
        addStripes(at: [0, 1.5, 0], body: [2.9, 1.25, 1.15], color: black,
                   offsets: [-1.05, -0.65, -0.25, 0.15, 0.55, 0.95])
        addStripes(at: [1.55, 2.15, 0], body: [1.1, 1.05, 1.05], color: black,
                   offsets: [-0.2, 0.05])
        add(.sphere, at: [-1.75, 1.55, 0], size: [0.24, 1.5, 0.24], color: fur, lean: -0.9)
        add(.sphere, at: [-2.33, 1.12, 0], size: [0.28, 0.45, 0.28], color: black, lean: -0.9)
    }

    mutating func addGiraffe(stride: Float) {
        let hide: SIMD3<Float> = [0.88, 0.62, 0.22]
        let patch: SIMD3<Float> = [0.32, 0.13, 0.03]
        add(.sphere, at: [0, 3.5, 0], size: [2.9, 1.6, 1.25], color: hide)
        add(.sphere, at: [1.75, 5.35, 0], size: [0.72, 4.1, 0.62], color: hide, lean: -0.42)
        add(.sphere, at: [2.85, 7.3, 0], size: [1.25, 0.72, 0.65], color: hide, lean: -0.25)
        for side in [-1, 1] as [Float] {
            for spot in [[-0.8, 3.75], [-0.05, 3.25], [0.7, 3.8]] as [SIMD2<Float>] {
                add(.sphere, at: [spot.x, spot.y, side * 0.52], size: [0.62, 0.55, 0.3],
                    color: patch)
            }
            for height in [4.4, 5.2, 6] as [Float] {
                add(.sphere, at: [1.75 + (height - 5.35) * 0.44, height, side * 0.25],
                    size: [0.38, 0.45, 0.2], color: patch)
            }
            // Horns, ears, and eyes.
            add(.cylinder, at: [2.5, 7.5, side * 0.16], size: [0.1, 0.6, 0.1], color: hide)
            add(.sphere, at: [2.5, 8.12, side * 0.16], size: [0.22, 0.2, 0.22], color: patch)
            add(.sphere, at: [2.3, 7.5, side * 0.45], size: [0.25, 0.2, 0.55], color: hide)
            add(.sphere, at: [3.05, 7.45, side * 0.31], size: [0.12, 0.13, 0.1],
                color: [0.02, 0.01, 0.0])
        }
        add(.sphere, at: [-1.55, 2.9, 0], size: [0.14, 1.6, 0.14], color: hide, lean: -0.3)
        add(.sphere, at: [-1.82, 2.05, 0], size: [0.3, 0.5, 0.3], color: patch)
        legs(x: 0.85, z: 0.38, height: 3, width: 0.3, color: hide, stride: stride)
    }

    mutating func addGazelle(stride: Float) {
        let hide: SIMD3<Float> = [0.7, 0.4, 0.14]
        let dark: SIMD3<Float> = [0.06, 0.035, 0.02]
        let white: SIMD3<Float> = [0.9, 0.88, 0.82]
        add(.sphere, at: [0, 1.75, 0], size: [2.1, 1, 0.75], color: hide)
        add(.sphere, at: [0, 1.53, 0], size: [1.85, 0.65, 0.76], color: white)
        for side in [-0.34, 0.34] as [Float] {
            add(.sphere, at: [0, 1.75, side], size: [1.45, 0.2, 0.14], color: dark)
        }
        add(.sphere, at: [1.02, 2.35, 0], size: [0.4, 1.25, 0.36], color: hide, lean: -0.5)
        add(.sphere, at: [1.5, 2.95, 0], size: [0.85, 0.52, 0.46], color: hide, lean: -0.3)
        for side in [-0.17, 0.17] as [Float] {
            add(.sphere, at: [1.18, 3.55, side], size: [0.11, 1.05, 0.11], color: dark,
                lean: 0.35)
            add(.sphere, at: [1.18, 3.15, side * 1.9], size: [0.18, 0.45, 0.2], color: hide,
                lean: 0.9)
            add(.sphere, at: [1.7, 3.02, side * 1.15], size: [0.11, 0.12, 0.09], color: dark)
        }
        add(.sphere, at: [-1.08, 1.9, 0], size: [0.2, 0.55, 0.2], color: dark, lean: -0.7)
        legs(x: 0.65, z: 0.22, height: 1.45, width: 0.15, color: hide, stride: stride)
    }
}
