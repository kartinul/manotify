import AppKit
import ArgumentParser

let version = "1.3.0"

struct Failure: LocalizedError {
    let errorDescription: String?
    init(_ message: String) { errorDescription = message }
}

func warn(_ message: String) {
    FileHandle.standardError.write(Data("warning: \(message)\n".utf8))
}

func printJSON(_ value: Any) {
    guard let data = try? JSONSerialization.data(withJSONObject: value, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]) else { return }
    print(String(decoding: data, as: UTF8.self))
}

/// Runs the CLI off the main thread so the main run loop stays free for notification callbacks.
public func launch() -> Never {
    if launchedBySystem { respondToSystemLaunch() }
    let arguments = Array(CommandLine.arguments.dropFirst())
    if arguments == ["--help-all"] {
        print(helpAll())
        exit(0)
    }
    Task {
        await Manotify.main(expandingFile(arguments))
        exit(0)
    }
    NSApplication.shared.run()
    exit(0)
}

struct Manotify: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Send native macOS notifications.",
        discussion: """
        With -n, -sf, -c and -i set that sender's left icon, and create the sender the first time. Without -n they add a thumbnail on the right.

        Exit codes: 0 ok, 1 error, 2 dismissed or timed out with -w, 64 bad usage.
        Every command's help in one go: manotify --help-all
        Docs: https://github.com/kartinul/manotify/wiki
        """,
        version: version,
        subcommands: [Send.self, List.self, Remove.self, Badge.self, SenderCommand.self, Auth.self, Status.self, OpenSettings.self],
        defaultSubcommand: Send.self
    )
}

/// Every command's full help in one read, the root first and then each subcommand in tree order, so an agent learns the whole tool from a single call.
func helpAll(columns: Int? = nil) -> String {
    func walk(_ command: ParsableCommand.Type, _ path: [String]) -> [String] {
        let path = path + [command._commandName]
        let help = Manotify.helpMessage(for: command, columns: columns).trimmingCharacters(in: .whitespacesAndNewlines)
        let children = command.configuration.subcommands.filter { $0.configuration.shouldDisplay }
        return ["=== \(path.joined(separator: " ")) ===\n\n\(help)"] + children.flatMap { walk($0, path) }
    }
    return walk(Manotify.self, []).joined(separator: "\n\n")
}
