/// The shape a firework shell makes when it bursts.
enum FireworkStyle: String, Codable, CaseIterable, Sendable {
    case peony, willow, ring, crackle, palm, serpent

    /// The kinds picked at random. The serpent comes on its own schedule instead.
    static let common: [FireworkStyle] = [.peony, .willow, .ring, .crackle, .palm]
}
