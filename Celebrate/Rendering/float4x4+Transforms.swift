import simd

extension float4x4 {
    /// Scales, then rotates about the vertical axis, then tilts, then moves.
    static func placed(
        at position: SIMD3<Float>, size: SIMD3<Float>, turn: Float = 0, lean: Float = 0
    ) -> float4x4 {
        var translate = matrix_identity_float4x4
        translate.columns.3 = SIMD4(position, 1)
        let turning = float4x4(simd_quatf(angle: turn, axis: [0, 1, 0]))
        let leaning = float4x4(simd_quatf(angle: lean, axis: [0, 0, 1]))
        return translate * turning * leaning * float4x4(diagonal: SIMD4(size, 1))
    }

    static func lookAt(eye: SIMD3<Float>, target: SIMD3<Float>) -> float4x4 {
        let back = normalize(eye - target)
        let right = normalize(cross([0, 1, 0], back))
        let up = cross(back, right)
        return float4x4(columns: (
            [right.x, up.x, back.x, 0],
            [right.y, up.y, back.y, 0],
            [right.z, up.z, back.z, 0],
            [-dot(right, eye), -dot(up, eye), -dot(back, eye), 1]
        ))
    }

    /// Right-handed perspective with Metal's 0...1 depth range.
    static func perspective(tangent: Float, aspect: Float, near: Float, far: Float) -> float4x4 {
        let y = 1 / tangent
        let z = far / (near - far)
        return float4x4(columns: (
            [y / aspect, 0, 0, 0], [0, y, 0, 0], [0, 0, z, -1], [0, 0, z * near, 0]
        ))
    }
}
