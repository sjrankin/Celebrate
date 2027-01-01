import CoreText

extension CTFramesetter {
    /// Lays out `text` with each line centered.
    static func centered(_ text: String, font: CTFont) -> CTFramesetter {
        var alignment = CTTextAlignment.center
        let style = withUnsafeBytes(of: &alignment) { bytes in
            var setting = CTParagraphStyleSetting(
                spec: .alignment, valueSize: bytes.count, value: bytes.baseAddress!
            )
            return CTParagraphStyleCreate(&setting, 1)
        }
        return CTFramesetterCreateWithAttributedString(
            CFAttributedString.styled(text, font: font, paragraph: style)
        )
    }
}
