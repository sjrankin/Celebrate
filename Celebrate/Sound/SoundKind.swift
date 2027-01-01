/// The noises a show makes.
enum SoundKind: CaseIterable, Sendable {
    // New kinds go last, so that the recordings before them do not change.
    case launch, burst, crackle, moo, saucer, rocket, squeal
}
