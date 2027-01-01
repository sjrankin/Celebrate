import SwiftUI

/// Shows just the icon where horizontal space is tight; the title is still read aloud.
struct AdaptiveLabelStyle: LabelStyle {
    @Environment(\.horizontalSizeClass) private var sizeClass

    func makeBody(configuration: Configuration) -> some View {
        if sizeClass == .compact {
            Label(configuration).labelStyle(.iconOnly)
        } else {
            Label(configuration).labelStyle(.titleAndIcon)
        }
    }
}

extension LabelStyle where Self == AdaptiveLabelStyle {
    static var adaptive: AdaptiveLabelStyle { AdaptiveLabelStyle() }
}
