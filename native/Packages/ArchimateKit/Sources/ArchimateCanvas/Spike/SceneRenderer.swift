import AppKit
import CoreText

/// Draws the generated view with Core Graphics and Core Text, into any context:
/// a view, a layer, a bitmap or a PDF. The context has its origin at the top left.
@MainActor
public final class SceneRenderer {
    /// Labels use the system font at its standard size (D-12, D-14).
    public static let font = NSFont.preferredFont(forTextStyle: .body)
    static let margin = 4.0
    static let fills = [
        CGColor(srgbRed: 1, green: 1, blue: 0.71, alpha: 1),
        CGColor(srgbRed: 0.71, green: 1, blue: 1, alpha: 1),
        CGColor(srgbRed: 0.79, green: 0.91, blue: 0.72, alpha: 1),
    ]
    static let borderColor = CGColor(gray: 0.35, alpha: 1)
    static let lineColor = CGColor(gray: 0.45, alpha: 1)

    private struct Label {
        let text: String
        let width: Double
        let lines: [(line: CTLine, width: Double)]
    }

    private var labels: [Int: Label] = [:]
    private let ascent = Double(CTFontGetAscent(font))
    private let descent = Double(CTFontGetDescent(font))
    private let lineHeight = (CTFontGetAscent(font) + CTFontGetDescent(font) + CTFontGetLeading(font)).rounded(.up)

    public init() {}

    /// Draws the boxes and lines that touch `clip`.
    public func draw(_ scene: SpikeScene, in context: CGContext, clip: CGRect) {
        context.saveGState()
        for box in scene.boxes where box.frame.intersects(clip) {
            draw(box, at: box.frame.origin, in: context)
        }
        // After every box, so that lines are always on top (diagram-engine.md §4).
        context.addPath(scene.linePath(clip: clip))
        context.setStrokeColor(Self.lineColor)
        context.setLineWidth(1)
        context.strokePath()
        context.restoreGState()
    }

    /// Draws one box with its label, with its top left corner at `origin`.
    public func draw(_ box: SpikeBox, at origin: CGPoint, in context: CGContext) {
        let frame = CGRect(origin: origin, size: box.frame.size)
        context.setFillColor(Self.fills[box.fill])
        context.fill(frame)
        context.setStrokeColor(Self.borderColor)
        context.stroke(frame.insetBy(dx: 0.5, dy: 0.5), width: 1)

        var baseline = frame.minY + Self.margin + ascent
        for (line, width) in label(for: box).lines {
            guard baseline + descent <= frame.maxY else { break }
            // Core Text draws upwards; the context runs downwards.
            context.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
            context.textPosition = CGPoint(x: frame.midX - width / 2, y: baseline)
            CTLineDraw(line, context)
            baseline += lineHeight
        }
    }

    /// The whole view as a one-page PDF, drawn by the code that draws the screen.
    public func pdfData(for scene: SpikeScene) -> Data {
        let data = NSMutableData()
        var page = CGRect(origin: .zero, size: scene.size)
        guard let consumer = CGDataConsumer(data: data),
              let context = CGContext(consumer: consumer, mediaBox: &page, nil) else { return Data() }
        context.beginPDFPage(nil)
        context.translateBy(x: 0, y: page.height)
        context.scaleBy(x: 1, y: -1)
        draw(scene, in: context, clip: page)
        context.endPDFPage()
        context.closePDF()
        return data as Data
    }

    /// The label broken into lines by Core Text, kept until the name or the width changes.
    private func label(for box: SpikeBox) -> Label {
        let width = box.frame.width - 2 * Self.margin
        if let label = labels[box.id], label.text == box.name, label.width == width {
            return label
        }
        let string = NSAttributedString(string: box.name, attributes: [
            NSAttributedString.Key(kCTFontAttributeName as String): Self.font,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor.black,
        ])
        let typesetter = CTTypesetterCreateWithAttributedString(string)
        var lines: [(line: CTLine, width: Double)] = []
        var start = 0
        while start < string.length {
            let count = max(CTTypesetterSuggestLineBreak(typesetter, start, width), 1)
            let line = CTTypesetterCreateLine(typesetter, CFRange(location: start, length: count))
            let lineWidth = CTLineGetTypographicBounds(line, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(line)
            lines.append((line, lineWidth))
            start += count
        }
        let label = Label(text: box.name, width: width, lines: lines)
        labels[box.id] = label
        return label
    }
}
