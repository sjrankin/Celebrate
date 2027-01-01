import simd

extension CameraPose {
    /// The point the camera looks at.
    static let target = SIMD3<Float>(0, 18, -4)

    /// Where the camera is when it has turned to `yaw`.
    func position(yaw: Float) -> SIMD3<Float> {
        Self.target + SIMD3(
            sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)
        ) * distance - [0, 9 * max(0, 1 - pitch * 3), 0]
    }
}
