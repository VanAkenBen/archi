/// The font of a diagram object as a model file stores it: an SWT font string, for example
/// `1|Arial|8.0|0|WINDOWS|1|0|0|0|0|0|0|0|0|1|0|0|0|0|Arial`.
/// What follows the style depends on the platform that wrote the file.
public struct FontString: RawRepresentable, Hashable, Sendable {
    /// The string as read, so writing it back changes nothing.
    public let rawValue: String
    public let name: String
    /// In points.
    public let height: Double
    public let isBold: Bool
    public let isItalic: Bool

    /// Nil for a string that SWT refuses; the Java app then draws the default font.
    public init?(rawValue: String) {
        // 1|name|height|style|rest: the "|" after the style must be there, the rest may be empty.
        let fields = rawValue.split(separator: "|", maxSplits: 4, omittingEmptySubsequences: false)
        guard fields.count == 5,
              Int(fields[0]) == 1,
              let height = Double(fields[2]), height >= 0, height.isFinite,
              let style = Int(fields[3])
        else { return nil }

        self.rawValue = rawValue
        name = String(fields[1])
        self.height = height
        // SWT.BOLD is 1, SWT.ITALIC is 2.
        isBold = style & 1 != 0
        isItalic = style & 2 != 0
    }
}
