/// The shape of a video: wide or tall, following how the screen is held.
struct VideoSize: Equatable, Sendable {
    static let landscape = VideoSize(width: 1920, height: 1080)
    static let portrait = VideoSize(width: 1080, height: 1920)

    let width: Int
    let height: Int

    private init(width: Int, height: Int) {
        self.width = width
        self.height = height
    }

    /// The shape to use for a view of the given width over height.
    init(viewAspect: Float) {
        self = viewAspect < 1 ? .portrait : .landscape
    }
}
