import CryptoKit
import Foundation

struct Reply: Codable, Equatable {
    var action: String
    var text: String?
    var data: String?
}

/// With several `-w` running on one sender, macOS gives every click to just one of them.
/// So each waiter has a file, and whoever gets the click puts the reply in the right one.
enum Mailbox {
    static let directory = Senders.directory.deletingLastPathComponent().appendingPathComponent("replies")

    static func file(_ identifier: String) -> URL {
        let key = "\(Bundle.main.bundleIdentifier ?? "") \(identifier)"
        return directory.appendingPathComponent(SHA256.hash(data: Data(key.utf8)).map { String(format: "%02x", $0) }.joined())
    }

    static func open(_ identifier: String) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        try Data().write(to: file(identifier))
    }

    static func deliver(_ reply: Reply, to identifier: String) {
        let file = file(identifier)
        guard FileManager.default.fileExists(atPath: file.path) else { return }
        try? JSONEncoder().encode(reply).write(to: file, options: .atomic)
    }

    static func take(_ identifier: String) -> Reply? {
        guard let data = try? Data(contentsOf: file(identifier)),
              let reply = try? JSONDecoder().decode(Reply.self, from: data) else { return nil }
        close(identifier)
        return reply
    }

    static func close(_ identifier: String) { try? FileManager.default.removeItem(at: file(identifier)) }
}
