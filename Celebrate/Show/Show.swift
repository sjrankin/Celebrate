import Foundation

/// Everything needed to run a show again exactly: the random seed and the timed actions.
struct Show: Codable, Equatable, Sendable {
    static let stepsPerSecond = 60
    static let currentVersion = 1

    var version = Show.currentVersion
    var seed: UInt64
    var scene: SceneKind = .newYear
    var automatic = true
    /// Length of the show, in simulation steps.
    var duration = 0
    /// Actions in the order they happened; `step` never decreases.
    var events: [ShowEvent] = []

    /// Adds an action, merging repeated camera moves on the same step.
    mutating func record(_ action: ShowAction, at step: Int) {
        if case .camera = action, let last = events.last, last.step == step,
           case .camera = last.action {
            events[events.count - 1].action = action
        } else {
            events.append(ShowEvent(step: step, action: action))
        }
    }

    func encoded() throws -> Data {
        let encoder = JSONEncoder()
        // Indented, so that a show can be read and edited as text.
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(self)
    }

    /// Reads a saved show, rejecting files made by a newer version of the app.
    static func decoded(from data: Data) throws -> Show {
        var show = try JSONDecoder().decode(Show.self, from: data)
        guard show.version <= currentVersion else { throw ShowError.newerVersion }
        show.events.sort { $0.step < $1.step }
        return show
    }
}
