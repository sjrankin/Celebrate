import simd

/// The space a placed solid takes up.
struct SolidBounds: Sendable {
    var mesh: MeshKind
    var low: SIMD3<Float>
    var high: SIMD3<Float>

    var size: SIMD3<Float> { high - low }
    var center: SIMD3<Float> { (low + high) / 2 }

    init(mesh: MeshKind, model: float4x4) {
        self.mesh = mesh
        // Cylinders, cones, and pyramids stand on their origin; the rest are centered on it.
        let isStanding = mesh == .cylinder || mesh == .cone || mesh == .pyramid
        var low = SIMD3<Float>(repeating: .infinity), high = -low
        for x in [-0.5, 0.5] as [Float] {
            for y in (isStanding ? [0, 1] : [-0.5, 0.5]) as [Float] {
                for z in [-0.5, 0.5] as [Float] {
                    let corner = model * SIMD4(x, y, z, 1)
                    let point = SIMD3(corner.x, corner.y, corner.z)
                    low = simd_min(low, point)
                    high = simd_max(high, point)
                }
            }
        }
        self.low = low
        self.high = high
    }

    var footprint: Obstacle {
        let middle = SIMD2(center.x, center.z)
        let half = SIMD2(size.x, size.z) / 2
        let isRound = (mesh == .cylinder || mesh == .sphere || mesh == .cone)
            && abs(half.x - half.y) < 0.1 * half.x
        return isRound ? .round(middle, radius: half.x) : .box(middle, half: half)
    }

    func contains(_ point: SIMD3<Float>) -> Bool {
        simd_reduce_min(point - low) > 0.1 && simd_reduce_min(high - point) > 0.1
    }
}
