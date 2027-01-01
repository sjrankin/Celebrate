/// The basic solids every scene is built from. Each is one unit in size.
enum MeshKind: CaseIterable, Sendable {
    case box, sphere, cone, cylinder, pyramid, heart, rounded, ring, ground
}
