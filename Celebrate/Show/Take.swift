/// A stretch of one show that is to go into a video.
struct Take: Equatable, Sendable {
    /// The show up to the end of the stretch; its duration is where the stretch stops.
    var show: Show
    /// The step at which the stretch begins.
    var start = 0

    var length: Int { max(0, show.duration - start) }
}
