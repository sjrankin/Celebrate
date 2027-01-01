import CoreGraphics
import CoreText
import Foundation

extension Array where Element == SIMD2<Float> {
    /// Evenly spaced points covering the letters of `text`, centered on zero.
    ///
    /// `x` runs from -0.5 to 0.5 across the full width; `y` uses the same unit and points up.
    static func points(spelling text: String, limit: Int = 3_600) -> Self {
        let words = text.split(whereSeparator: \.isWhitespace)
        guard !words.isEmpty else { return [] }
        let message = words.joined(separator: " ")

        let width = 1024
        let height = 512
        guard let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
            space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue
        ) else { return [] }

        // Use the largest size at which every word fits on a line and all lines fit the box.
        var size: CGFloat = 240
        var framesetter: CTFramesetter
        var needed: CGSize
        repeat {
            let font = CTFontCreateUIFontForLanguage(.emphasizedSystem, size, nil)
                ?? CTFontCreateWithName("Helvetica-Bold" as CFString, size, nil)
            framesetter = .centered(message, font: font)
            needed = CTFramesetterSuggestFrameSizeWithConstraints(
                framesetter, CFRange(), nil,
                CGSize(width: CGFloat(width), height: .greatestFiniteMagnitude), nil
            )
            let widest = words.map {
                CTLineGetTypographicBounds(
                    CTLineCreateWithAttributedString(
                        CFAttributedString.styled(String($0), font: font)
                    ), nil, nil, nil
                )
            }.max() ?? 0
            if needed.height <= CGFloat(height) && widest <= Double(width) { break }
            size *= 0.9
        } while size > 24

        let textHeight = Swift.min(needed.height.rounded(.up) + 2, CGFloat(height))
        let box = CGRect(x: 0, y: (CGFloat(height) - textHeight) / 2,
                         width: CGFloat(width), height: textHeight)
        let frame = CTFramesetterCreateFrame(
            framesetter, CFRange(), CGPath(rect: box, transform: nil), nil
        )
        CTFrameDraw(frame, context)
        guard let data = context.data else { return [] }
        let pixels = data.bindMemory(to: UInt8.self, capacity: width * height)

        func sample(spacing: Int) -> [SIMD2<Float>] {
            var result: [SIMD2<Float>] = []
            for row in stride(from: spacing / 2, to: height, by: spacing) {
                for column in stride(from: spacing / 2, to: width, by: spacing)
                where pixels[row * width + column] > 127 {
                    result.append(SIMD2(
                        Float(column) / Float(width) - 0.5,
                        Float(height / 2 - row) / Float(width)
                    ))
                }
            }
            return result
        }

        var spacing = 4
        var points = sample(spacing: spacing)
        while points.count > limit {
            spacing += 1
            points = sample(spacing: spacing)
        }
        return points
    }
}
