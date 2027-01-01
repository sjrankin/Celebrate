/// The color a traffic light is showing. The avenue and the cross street take turns, each
/// turn ending with yellow and then a moment when both are red, to clear the crossing.
enum TrafficSignal: Equatable, Sendable {
    case green, yellow, red

    static let cycle: Float = 24
    static let greenTime: Float = 7
    static let yellowTime: Float = 2

    init(isCross: Bool, time: Float) {
        let into = Self.intoTurn(isCross: isCross, time: time)
        self = into < Self.greenTime ? .green
            : into < Self.greenTime + Self.yellowTime ? .yellow : .red
    }

    /// The first moment from `time` on when a vehicle may set off across.
    static func nextGreen(isCross: Bool, from time: Float) -> Float {
        let into = intoTurn(isCross: isCross, time: time)
        return into <= greenTime ? time : time + cycle - into
    }

    private static func intoTurn(isCross: Bool, time: Float) -> Float {
        let into = (time - (isCross ? cycle / 2 : 0)).truncatingRemainder(dividingBy: cycle)
        return into < 0 ? into + cycle : into
    }
}
