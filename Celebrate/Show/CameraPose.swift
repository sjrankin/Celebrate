/// Where the viewer stands, relative to the middle of the scene.
struct CameraPose: Codable, Equatable, Sendable {
    /// Rotation around the vertical axis, in radians.
    var yaw: Float = 0
    /// Elevation above the ground, in radians.
    var pitch: Float = 0.02
    var distance: Float = 66

    static let yawLimits: ClosedRange<Float> = -1.0...1.0
    static let pitchLimits: ClosedRange<Float> = -0.08...0.6
    static let distanceLimits: ClosedRange<Float> = 40...95

    /// Returns a copy that stays within the area the scenes are built to be seen from.
    func clamped() -> CameraPose {
        CameraPose(
            yaw: min(max(yaw, Self.yawLimits.lowerBound), Self.yawLimits.upperBound),
            pitch: min(max(pitch, Self.pitchLimits.lowerBound), Self.pitchLimits.upperBound),
            distance: min(max(distance, Self.distanceLimits.lowerBound),
                          Self.distanceLimits.upperBound)
        )
    }
}
