import simd

extension SceneLayout {
    /// Whether a pair of eyes at `spot` has no trunk or branch over or under it, as seen
    /// from the starting viewpoint, at either end of the camera's gentle sway or between.
    func isClearOfTrees(_ spot: SIMD3<Float>) -> Bool {
        let pose = CameraPose()
        let sway: [Float] = [-0.07, 0, 0.07]
        return sway.allSatisfy { yaw in
            let camera = pose.position(yaw: yaw)
            let back = normalize(camera - CameraPose.target)
            let right = normalize(cross([0, 1, 0], back))
            let up = cross(back, right)
            /// Where a point appears, and how far off it is.
            func seen(_ point: SIMD3<Float>) -> (at: SIMD2<Float>, depth: Float) {
                let offset = point - camera
                let depth = max(1, -dot(offset, back))
                return (SIMD2(dot(offset, right), dot(offset, up)) / depth, depth)
            }
            let eyes = seen(spot)
            return limbs.allSatisfy { limb in
                let a = seen(limb.start), b = seen(limb.end)
                let along = b.at - a.at
                let t = max(0, min(1, dot(eyes.at - a.at, along)
                    / max(length_squared(along), 1e-9)))
                let reach = 0.5 / eyes.depth + limb.width / 2 / simd_mix(a.depth, b.depth, t)
                return distance(eyes.at, a.at + along * t) > reach
            }
        }
    }

    /// Picks places for eyes in the gaps between the trees, spread apart from each other.
    mutating func placeEyes(count: Int) {
        for _ in 0..<20_000 where eyes.count < count {
            let spot = SIMD3<Float>(
                random.float(-32...32), random.float(0.8...5), random.float(-16...9)
            )
            if eyes.allSatisfy({ distance($0, spot) > 9 }) && isClearOfTrees(spot) {
                eyes.append(spot)
            }
        }
    }
}
