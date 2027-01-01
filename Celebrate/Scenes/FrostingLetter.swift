import simd

/// A letter as the strokes of a piping bag. Heights are in capital letters: the baseline is
/// at 0 and the top of a capital at 1. Only the letters of the birthday greeting are here.
struct FrostingLetter: Sendable {
    var width: Float
    var strokes: [[SIMD2<Float>]]

    /// A closed oval, as one stroke.
    private static func bowl(_ center: SIMD2<Float>, _ radius: SIMD2<Float>) -> [SIMD2<Float>] {
        (0...16).map { step in
            let angle = Float(step) / 16 * 2 * .pi
            return center + radius * SIMD2(cos(angle), sin(angle))
        }
    }

    static let all: [Character: FrostingLetter] = [
        "H": FrostingLetter(width: 0.62, strokes: [
            [[0, 0], [0, 1]], [[0.62, 0], [0.62, 1]], [[0, 0.5], [0.62, 0.5]],
        ]),
        "B": FrostingLetter(width: 0.58, strokes: [
            [[0, 0], [0, 1]],
            [[0, 1], [0.34, 1], [0.5, 0.87], [0.5, 0.66], [0.34, 0.53], [0, 0.53]],
            [[0.34, 0.53], [0.58, 0.39], [0.58, 0.14], [0.4, 0], [0, 0]],
        ]),
        "a": FrostingLetter(width: 0.5, strokes: [
            bowl([0.25, 0.32], [0.25, 0.32]), [[0.5, 0.66], [0.5, 0]],
        ]),
        "d": FrostingLetter(width: 0.5, strokes: [
            bowl([0.25, 0.32], [0.25, 0.32]), [[0.5, 1], [0.5, 0]],
        ]),
        "h": FrostingLetter(width: 0.48, strokes: [
            [[0, 0], [0, 1]], [[0, 0.44], [0.2, 0.64], [0.38, 0.62], [0.48, 0.45], [0.48, 0]],
        ]),
        "i": FrostingLetter(width: 0.08, strokes: [
            [[0.04, 0], [0.04, 0.64]], [[0.04, 0.9], [0.04, 0.94]],
        ]),
        "p": FrostingLetter(width: 0.5, strokes: [
            [[0, 0.66], [0, -0.35]], bowl([0.25, 0.32], [0.25, 0.32]),
        ]),
        "r": FrostingLetter(width: 0.4, strokes: [
            [[0, 0], [0, 0.65]], [[0, 0.42], [0.16, 0.63], [0.4, 0.62]],
        ]),
        "t": FrostingLetter(width: 0.4, strokes: [
            [[0.15, 0.94], [0.15, 0.12], [0.24, 0], [0.4, 0.05]], [[0, 0.65], [0.38, 0.65]],
        ]),
        "y": FrostingLetter(width: 0.5, strokes: [
            [[0, 0.65], [0.25, 0.03]], [[0.5, 0.65], [0.12, -0.35]],
        ]),
    ]
}
