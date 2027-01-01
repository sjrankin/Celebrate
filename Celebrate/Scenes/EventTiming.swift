/// How often the scenes' own events happen. The fireworks and messages are not affected.
struct EventTiming: Equatable, Sendable {
    /// Show time from which the events are counted.
    var since: Float = 0
    var rocketInterval: ClosedRange<Float>
    /// Seconds after ignition when the next rocket starts rolling out, and how long it takes.
    var rollOutStart: Float
    var rollOutDuration: Float
    var saucerInterval: ClosedRange<Float>
    /// Seconds into a visit when replacement cows start walking in, and how long they take.
    var cowsReturn: Float
    var cowsWalk: Float
    var balloonInterval: ClosedRange<Float>
    var balloonReplacementDelay: Float

    static let normal = EventTiming(
        rocketInterval: 60...180, rollOutStart: 20, rollOutDuration: 16,
        saucerInterval: 210...270, cowsReturn: 65, cowsWalk: 12,
        balloonInterval: 60...90, balloonReplacementDelay: 10
    )

    /// For debugging: waits cut by 80%. A rocket or saucer still needs time to finish its act,
    /// so their shortest waits are no shorter than that.
    static let quick = EventTiming(
        rocketInterval: 19...36, rollOutStart: 14, rollOutDuration: 5,
        saucerInterval: 48...54, cowsReturn: 41, cowsWalk: 6,
        balloonInterval: 12...18, balloonReplacementDelay: 2
    )
}
