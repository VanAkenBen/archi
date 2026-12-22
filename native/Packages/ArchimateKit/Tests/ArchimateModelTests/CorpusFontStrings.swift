import Foundation

/// The font strings in the model corpus: the `font` attribute of every model, also inside the archive files.
enum CorpusFontStrings {
    // This file is in native/Packages/ArchimateKit/Tests/ArchimateModelTests/.
    static let folder = URL(filePath: #filePath)
        .appending(path: "../../../../../Reference/corpus")
        .standardizedFileURL

    static func scan() throws -> Set<String> {
        var found: Set<String> = []
        let files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        for file in files where file.pathExtension == "archimate" {
            for match in try modelXML(of: file).matches(of: /\sfont="([^"]*)"/) {
                found.insert(String(match.1))
            }
        }
        return found
    }

    /// An archive file is a zip with the model in `model.xml`. The package has no zip reader before FMT-03, so `unzip` reads it.
    private static func modelXML(of file: URL) throws -> String {
        let data = try Data(contentsOf: file)
        guard data.starts(with: [0x50, 0x4B]) else {
            return String(decoding: data, as: UTF8.self)
        }
        let unzip = Process()
        unzip.executableURL = URL(filePath: "/usr/bin/unzip")
        unzip.arguments = ["-p", file.path, "model.xml"]
        let output = Pipe()
        unzip.standardOutput = output
        try unzip.run()
        let xml = output.fileHandleForReading.readDataToEndOfFile()
        unzip.waitUntilExit()
        return String(decoding: xml, as: UTF8.self)
    }
}
