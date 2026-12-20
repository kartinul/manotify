import ArgumentParser
import Foundation

/// Inserts a `send --file` JSON's options ahead of the command-line ones, so the command line wins.
/// shortcut: the first parse validates the command line alone, so a flag that needs a key from the file (--repeat with "in") fails; split validation if that bites.
func expandingFile(_ args: [String]) -> [String] {
    guard let send = try? Manotify.parseAsRoot(args) as? Send, let file = send.file else { return args }
    do {
        guard let data = FileManager.default.contents(atPath: file) else { throw ValidationError("can't read --file \(file)") }
        let at = args.first == "send" ? 1 : 0
        return Array(args[..<at]) + (try fileArgs(data)) + args[at...]
    } catch {
        Manotify.exit(withError: error)
    }
}

func fileArgs(_ data: Data) throws -> [String] {
    guard let object = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
        throw ValidationError("--file must hold a JSON object")
    }
    return try object.keys.sorted().filter { $0 != "$schema" }.flatMap { try tokens($0, object[$0]!) }
}

private func isBool(_ value: Any) -> Bool {
    CFGetTypeID(value as CFTypeRef) == CFBooleanGetTypeID()
}

private func tokens(_ key: String, _ value: Any) throws -> [String] {
    if value is NSNull { return [] }
    if isBool(value) { return value as! Bool ? ["--\(key)"] : [] }
    if key == "user-info", !(value is String) {
        let json = try JSONSerialization.data(withJSONObject: value, options: [.sortedKeys, .fragmentsAllowed])
        return ["--user-info=" + String(decoding: json, as: UTF8.self)]
    }
    if let list = value as? [Any] { return try list.map { try token(key, $0) } }
    return [try token(key, value)]
}

private func token(_ key: String, _ value: Any) throws -> String {
    switch value {
    case let text as String: "--\(key)=\(text)"
    case let number as NSNumber where !isBool(number): "--\(key)=\(number)"
    default: throw ValidationError("bad value for \"\(key)\" in --file")
    }
}
