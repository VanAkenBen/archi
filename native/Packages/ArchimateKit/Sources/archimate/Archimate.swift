import ArchimateModel
import ArgumentParser

@main
struct Archimate: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "archimate",
        abstract: "The command-line tool of Archimate, a native Mac app for ArchiMate models.",
        version: AppVersion.current
    )
}
