import simd

/// A small creature that wanders about its home.
struct Animal: Sendable {
    enum Species: Sendable {
        case sheep, duck, rabbit, fox, cat, dog, bear, lion, tiger, giraffe, gazelle
    }

    var species: Species
    var home: SIMD3<Float>
    var size: Float = 1
    /// The color of its fur, where creatures of one kind differ.
    var coat: SIMD3<Float>?
    /// A tabby's dark bands.
    var isStriped = false
    /// A cat's set places and the ways between them, where there are things to go round.
    var rounds: CatRounds?

    /// How far it strays, compared with a cow.
    var range: Float {
        switch species {
        case .sheep: 0.8
        case .bear: 0.9
        case .giraffe: 1
        case .lion, .tiger: 1.2
        case .gazelle: 1.6
        case .duck: 0.5
        case .rabbit: 1.1
        case .fox, .cat: 1.6
        case .dog: 2.2
        }
    }

    /// Where its wandering has taken it. Worked out from the seed and time alone.
    func walk(index: Int, seed: UInt64, time: Float) -> SaucerVisit.Cow {
        if let rounds, !rounds.stops.isEmpty {
            return roundsWalk(rounds, index: index, seed: seed, time: time)
        }
        var walk = SaucerVisit.Cow.grazing(around: home, index: index, seed: seed, time: time)
        walk.position = home + (walk.position - home) * range
        return walk
    }
}
