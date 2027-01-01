import simd

extension CameraPose {
    /// The tangent of half the vertical field of view. Tall views see more sky, so that a
    /// message still fits across them.
    static func tangent(aspect: Float) -> Float {
        max(0.44, 0.43 / aspect)
    }

    /// The height at the top edge of the view, out where the fireworks burst.
    func topOfView(aspect: Float) -> Float {
        let eye = position(yaw: 0)
        let pitchUp = atan((Self.target.y - eye.y) / (eye.z - Self.target.z))
        let depth = eye.z + 18
        return eye.y + depth * tan(pitchUp + atan(Self.tangent(aspect: aspect)))
    }
}
