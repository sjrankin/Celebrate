import simd

/// The places one cat visits, and the ways between them that go round whatever is there.
struct CatRounds: Sendable {
    private static let cell: Float = 0.4

    /// Spots on the ground (top and foot the same) and things to get up on.
    private(set) var stops: [Perch] = []
    /// The way from one stop's foot to another's, as points to walk through in turn.
    private(set) var ways: [[[SIMD3<Float>]]] = []

    /// Rounds within a patch of ground, keeping the cat's middle `clearance` away from
    /// anything solid. Places that cannot be reached are left out.
    init(
        low: SIMD2<Float>, high: SIMD2<Float>, clearance: Float, perches: [Perch],
        obstacles: [Obstacle], random: inout SeededGenerator
    ) {
        let columns = Int((high.x - low.x) / Self.cell) + 1
        let rows = Int((high.y - low.y) / Self.cell) + 1
        func point(_ index: Int) -> SIMD2<Float> {
            low + SIMD2(Float(index % columns), Float(index / columns)) * Self.cell
        }
        let isOpen = (0..<columns * rows).map { index in
            !obstacles.contains { $0.covers(point(index), margin: clearance) }
        }
        func nearest(_ spot: SIMD2<Float>) -> Int? {
            isOpen.indices.filter { isOpen[$0] }
                .min { simd_distance(point($0), spot) < simd_distance(point($1), spot) }
        }
        /// Whether a straight walk stays clear.
        func isClear(_ from: SIMD2<Float>, _ to: SIMD2<Float>) -> Bool {
            let steps = max(1, Int(simd_distance(from, to) / 0.15))
            return (0...steps).allSatisfy { step in
                let spot = simd_mix(from, to, SIMD2(repeating: Float(step) / Float(steps)))
                return !obstacles.contains { $0.covers(spot, margin: clearance - 0.1) }
            }
        }
        /// For every cell, the one before it on a shortest way from `start`.
        func search(from start: Int) -> [Int?] {
            var before: [Int?] = Array(repeating: nil, count: isOpen.count)
            before[start] = start
            var queue = [start]
            var next = 0
            while next < queue.count {
                let here = queue[next]
                next += 1
                let column = here % columns, row = here / columns
                // Straight steps first, so that paths do not zigzag.
                for (dx, dz) in [(1, 0), (-1, 0), (0, 1), (0, -1),
                                 (1, 1), (-1, 1), (1, -1), (-1, -1)] {
                    let x = column + dx, z = row + dz
                    guard x >= 0, x < columns, z >= 0, z < rows else { continue }
                    let there = z * columns + x
                    guard isOpen[there], before[there] == nil else { continue }
                    // No cutting across the corner of something.
                    guard isOpen[row * columns + x], isOpen[z * columns + column] else { continue }
                    before[there] = here
                    queue.append(there)
                }
            }
            return before
        }

        // Places on the ground to wander between, then what there is to climb.
        var wanted: [Perch] = []
        var tries = 0
        while wanted.count < 7 && tries < 400 {
            tries += 1
            let spot = SIMD2(random.float(low.x...high.x), random.float(low.y...high.y))
            guard !obstacles.contains(where: { $0.covers(spot, margin: clearance + 0.2) })
            else { continue }
            wanted.append(Perch(top: [spot.x, 0, spot.y], foot: [spot.x, 0, spot.y]))
        }
        wanted += perches.filter { perch in
            let foot = SIMD2(perch.foot.x, perch.foot.z)
            return !obstacles.contains { $0.covers(foot, margin: clearance - 0.05) }
        }
        guard high.x > low.x, let first = wanted.first,
            let home = nearest([first.foot.x, first.foot.z])
        else { return }
        let reachable = search(from: home)
        let kept = wanted.compactMap { stop -> (stop: Perch, cell: Int)? in
            guard let cell = nearest([stop.foot.x, stop.foot.z]), reachable[cell] != nil
            else { return nil }
            return (stop, cell)
        }
        stops = kept.map(\.stop)
        ways = kept.map { from in
            let before = search(from: from.cell)
            return kept.map { to in
                var cells = [to.cell]
                while let last = cells.last, last != from.cell, let previous = before[last] {
                    cells.append(previous)
                }
                var points = [SIMD2(from.stop.foot.x, from.stop.foot.z)]
                points += cells.reversed().map(point)
                points.append([to.stop.foot.x, to.stop.foot.z])
                // Straighten: head for the furthest point that can be walked to directly.
                var way = [points[0]]
                var index = 0
                while index < points.count - 1 {
                    var reach = points.count - 1
                    while reach > index + 1 && !isClear(points[index], points[reach]) {
                        reach -= 1
                    }
                    way.append(points[reach])
                    index = reach
                }
                return way.map { SIMD3($0.x, 0, $0.y) }
            }
        }
    }
}
