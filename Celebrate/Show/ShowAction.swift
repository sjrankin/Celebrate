/// Something the person running a show did.
enum ShowAction: Codable, Equatable, Sendable {
    case changeScene(SceneKind)
    /// Fire a rocket from the given spot on the ground.
    case launch(style: FireworkStyle, x: Float, z: Float)
    /// Spell out a message with fireworks.
    case message(String)
    case automatic(Bool)
    /// The debugging switch that makes the scene's own events come much sooner.
    case quickEvents(Bool)
    case camera(CameraPose)
    /// The width of the view over its height, which decides how high rockets may climb.
    case viewShape(aspect: Float)
}
