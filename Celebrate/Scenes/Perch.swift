/// Something a cat can get up onto.
struct Perch: Sendable {
    /// Where its paws rest on top.
    var top: SIMD3<Float>
    /// The ground in front of it, from which it leaps up and to which it leaps down.
    var foot: SIMD3<Float>
}
