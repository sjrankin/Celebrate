/// One vehicle's journey up to and past its stop line.
struct TrafficRun: Sendable {
    static let braking: Float = 6
    /// Room each waiting vehicle takes up.
    static let queueSpace: Float = 8.5

    /// When it would reach the stop line if nothing held it up.
    var due: Float
    /// Its place in the line, and when it sets off again, if it has to stop.
    var wait: (place: Int, until: Float)?

    /// When the vehicle behind may treat this one as gone past the stop line.
    var cleared: Float {
        guard let wait else { return due }
        return wait.until + 0.75 + Float(wait.place) * Self.queueSpace / Vehicle.speed
    }

    /// A run that gives way to the light and to the vehicle ahead.
    init(due: Float, isCross: Bool, after ahead: TrafficRun?) {
        self.due = due
        let isBlocked = ahead.map { due < $0.cleared + 2 } ?? false
        guard isBlocked || TrafficSignal(isCross: isCross, time: due) != .green else { return }
        var place = 0
        var earliest = due + 0.75
        if let ahead, let last = ahead.wait {
            // Still standing there, or only just pulling away, when this one arrives.
            if ahead.cleared > due - 1.5 { place = last.place + 1 }
            earliest = max(earliest, last.until + 1.6)
        }
        wait = (place, TrafficSignal.nextGreen(isCross: isCross, from: earliest))
    }

    /// Distance past the stop line (negative before it) at `time`.
    func offset(at time: Float) -> Float {
        let speed = Vehicle.speed
        guard let wait else { return (time - due) * speed }
        let spot = -Float(wait.place) * Self.queueSpace
        // The time and room it takes to stop from full speed, or to regain it.
        let ramp = speed / Self.braking
        let room = speed * ramp / 2
        let brakeAt = due + (spot - room) / speed
        if time < brakeAt { return (time - due) * speed }
        if time < wait.until {
            let braked = min(time - brakeAt, ramp)
            return spot - room + speed * braked - Self.braking * braked * braked / 2
        }
        let gone = time - wait.until
        return gone < ramp
            ? spot + Self.braking * gone * gone / 2 : spot + room + speed * (gone - ramp)
    }
}
