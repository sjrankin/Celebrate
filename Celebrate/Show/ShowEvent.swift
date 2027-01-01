/// An action and the simulation step on which it happens.
struct ShowEvent: Codable, Equatable, Sendable {
    var step: Int
    var action: ShowAction
}
