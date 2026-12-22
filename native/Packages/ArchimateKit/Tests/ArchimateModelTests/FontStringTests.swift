import ArchimateModel
import Testing

struct FontStringTests {
    // A scan that fails gives no cases here; corpusScanFindsFontStrings then fails.
    static let corpusStrings = ((try? CorpusFontStrings.scan()) ?? []).sorted()

    @Test func corpusScanFindsFontStrings() throws {
        let found = try CorpusFontStrings.scan()
        #expect(
            found.contains("1|Arial|8.0|0|WINDOWS|1|0|0|0|0|0|0|0|0|1|0|0|0|0|Arial"),
            "The string of Archisurance, a plain file, was not found"
        )
        #expect(
            found.contains("1|Arial|11.25|0|WINDOWS|1|-15|0|0|0|400|0|0|0|0|3|2|1|34|Arial"),
            "The string of canvas-bmc, an archive file, was not found"
        )
    }

    @Test(arguments: corpusStrings)
    func corpusStringIsWrittenBackUnchanged(string: String) throws {
        let font = try #require(FontString(rawValue: string), "The string does not read")
        #expect(font.rawValue == string)

        // The three fields, written as the Java app writes them, are the head of the string.
        let style = (font.isBold ? 1 : 0) + (font.isItalic ? 2 : 0)
        #expect(string.hasPrefix("1|\(font.name)|\(font.height)|\(style)|"))
    }

    @Test(arguments: [
        // Written on Windows; both are in the corpus.
        ("1|Arial|8.0|0|WINDOWS|1|0|0|0|0|0|0|0|0|1|0|0|0|0|Arial", "Arial", 8.0, false, false),
        ("1|Segoe UI|9.75|0|WINDOWS|1|-13|0|0|0|400|0|0|0|0|3|2|1|34|Segoe UI", "Segoe UI", 9.75, false, false),
        // The form the Java app writes on a Mac.
        ("1|Lucida Grande|12.0|0|COCOA|1|LucidaGrande", "Lucida Grande", 12.0, false, false),
        ("1|Helvetica Neue|10.5|1|COCOA|1|HelveticaNeue-Bold", "Helvetica Neue", 10.5, true, false),
        // Another platform, and nothing after the style.
        ("1|Sans|9.0|2|GTK|1|", "Sans", 9.0, false, true),
        ("1|Arial|14|3|", "Arial", 14.0, true, true),
    ])
    func readsNameHeightAndStyle(string: String, name: String, height: Double, isBold: Bool, isItalic: Bool) throws {
        let font = try #require(FontString(rawValue: string), "The string does not read")
        #expect(font.name == name)
        #expect(font.height == height)
        #expect(font.isBold == isBold)
        #expect(font.isItalic == isItalic)
        #expect(font.rawValue == string)
    }

    @Test(arguments: [
        "",
        "Arial",
        "2|Arial|8.0|0|",
        "1|Arial|tall|0|",
        "1|Arial|-8.0|0|",
        "1|Arial|8.0|bold|",
        // SWT needs the "|" after the style.
        "1|Arial|8.0|0",
    ])
    func givesNoValueForAStringSWTRefuses(string: String) {
        #expect(FontString(rawValue: string) == nil)
    }
}
