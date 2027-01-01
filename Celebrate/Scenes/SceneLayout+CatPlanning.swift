import simd

extension SceneLayout {
    /// Gives every cat, in whatever scene, its rounds: ways about its own patch that go
    /// round everything standing there, and things to get up on. Any solid a scene adds is
    /// allowed for without further work.
    mutating func planCatRounds() {
        let cats = animals.indices.filter { animals[$0].species == .cat }
        guard !cats.isEmpty else { return }
        let solids = instances.flatMap { mesh, placed in
            mesh == .ground || mesh == .ring
                ? [] : placed.map { SolidBounds(mesh: mesh, model: $0.model) }
        }
        // Ground that other creatures wander over is left to them.
        let reserved = obstacles
            + (cattle + horses).map { Obstacle.box([$0.x, $0.z], half: [5, 4]) }
            + animals.filter { $0.species != .cat }.map {
                Obstacle.box([$0.home.x, $0.home.z], half: SIMD2(4, 3) * $0.range + 0.8)
            }

        var all: [Obstacle] = reserved
        for index in cats {
            let cat = animals[index]
            let clearance = cat.size
            let home = SIMD2(cat.home.x, cat.home.z)
            let reach = SIMD2<Float>(6 + 4 * cat.size, 5 + 4 * cat.size)
            var low = home - reach, high = home + reach
            // Cats side by side divide the ground between them, so that they never meet.
            for other in cats where other != index {
                let there = animals[other].home
                guard abs(there.z - home.y) < reach.y * 2 else { continue }
                let middle = (there.x + home.x) / 2
                if there.x < home.x {
                    low.x = max(low.x, middle + clearance)
                } else {
                    high.x = min(high.x, middle - clearance)
                }
            }
            // Whatever is no higher than the cat's back is in its way.
            let inTheWay = solids.filter {
                $0.high.y > 0.2 && $0.low.y < 1.5 * cat.size + 0.3
                    && $0.high.x > low.x - 2 && $0.low.x < high.x + 2
                    && $0.high.z > low.y - 2 && $0.low.z < high.y + 2
            }
            let obstacles = reserved + inTheWay.map(\.footprint)
            var random = SeededGenerator(seed: UInt64(index) &+ 411)
            let rounds = CatRounds(
                low: low, high: high, clearance: clearance,
                perches: perches(for: cat, among: inTheWay), obstacles: obstacles,
                random: &random
            )
            animals[index].rounds = rounds
            all += inTheWay.map(\.footprint)
        }
        obstacles = all
    }

    /// Things near home that are low and broad enough to get up on, with a clear leap.
    private func perches(for cat: Animal, among solids: [SolidBounds]) -> [Perch] {
        let broad = max(1.05, 1.8 * cat.size)
        let candidates = solids.filter {
            $0.high.y > 0.4 && $0.high.y < 2.6 && $0.low.y < 1
                && min($0.size.x, $0.size.z) >= broad && max($0.size.x, $0.size.z) <= 6
        }
        let perches = candidates.compactMap { target -> Perch? in
            let top = SIMD3(target.center.x, target.high.y, target.center.z)
            let foot = SIMD3(top.x, 0, target.high.z + cat.size + 0.2)
            let isBlocked = (1..<12).contains { step in
                let progress = Float(step) / 12
                var point = simd_mix(foot, top, SIMD3(repeating: progress))
                point.y += 5 * progress * (1 - progress) + 0.2
                return solids.contains {
                    $0.contains(point) && distance($0.center, target.center) > 0.5
                }
            }
            return isBlocked ? nil : Perch(top: top, foot: foot)
        }
        let nearest = perches.sorted {
            distance($0.foot, cat.home) < distance($1.foot, cat.home)
        }
        return Array(nearest.prefix(4))
    }
}
