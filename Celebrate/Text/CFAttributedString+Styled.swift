import CoreText
import Foundation

extension CFAttributedString {
    static func styled(
        _ text: String, font: CTFont, paragraph: CTParagraphStyle? = nil
    ) -> CFAttributedString {
        var attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): font
        ]
        if let paragraph {
            attributes[NSAttributedString.Key(kCTParagraphStyleAttributeName as String)] = paragraph
        }
        return NSAttributedString(string: text, attributes: attributes)
    }
}
