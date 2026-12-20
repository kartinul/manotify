import ArgumentParser
import XCTest
@testable import ManotifyKit

final class FileInputTests: XCTestCase {
    private func args(_ json: String) throws -> [String] {
        try fileArgs(Data(json.utf8))
    }

    private func send(_ json: String, _ cli: [String] = []) throws -> Send {
        try Manotify.parseAsRoot(try args(json) + cli) as! Send
    }

    func testScalarsBoolsAndArrays() throws {
        let tokens = try args(#"{"$schema": "x", "title": "hi", "badge": 1, "relevance": 0, "wait": true, "json": false, "group": null, "action": ["a:A", "b:B"]}"#)
        XCTAssertEqual(tokens, ["--action=a:A", "--action=b:B", "--badge=1", "--relevance=0", "--title=hi", "--wait"])
    }

    func testParsesIntoSend() throws {
        let parsed = try send(#"{"title": "hi", "badge": 1, "relevance": 0.5, "reply": "-", "exec": "-x", "symbol": "bell", "level": "passive"}"#)
        XCTAssertEqual(parsed.title, "hi")
        XCTAssertEqual(parsed.badge, 1)
        XCTAssertEqual(parsed.relevance, 0.5)
        XCTAssertEqual(parsed.reply, "-")
        XCTAssertEqual(parsed.exec, "-x")
        XCTAssertEqual(parsed.icon.symbol, "bell")
        XCTAssertEqual(parsed.level, .passive)
    }

    func testUserInfoObjectIsSerialized() throws {
        XCTAssertEqual(try args(#"{"user-info": {"b": [1, 2], "a": "x"}}"#), [#"--user-info={"a":"x","b":[1,2]}"#])
        XCTAssertEqual(try args(#"{"user-info": [1]}"#), ["--user-info=[1]"])
        XCTAssertEqual(try send(#"{"title": "t", "user-info": "{\"k\":1}"}"#).userInfo, #"{"k":1}"#)
    }

    func testCommandLineWins() throws {
        let parsed = try send(#"{"title": "file", "action": ["a:A"], "wait": true}"#, ["-t", "cli", "-A", "b:B", "-w", "-sf", "bell", "-f", "x.json"])
        XCTAssertEqual(parsed.title, "cli")
        XCTAssertEqual(parsed.action.map(\.id), ["a", "b"])
        XCTAssertTrue(parsed.wait)
        XCTAssertEqual(parsed.icon.symbol, "bell")
        XCTAssertEqual(parsed.file, "x.json")
    }

    func testBadInput() {
        for json in ["[1]", "nope", #"{"title": {"a": 1}}"#, #"{"action": [true]}"#] {
            XCTAssertThrowsError(try args(json), json)
        }
    }

    func testFileFlagValueIsNotStolenByTitle() throws {
        let parsed = try Manotify.parseAsRoot(["-b", "-f"]) as! Send
        XCTAssertEqual(parsed.body, "-f")
        XCTAssertNil(parsed.file)
    }

    func testSchemaMatchesOptions() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../schema/send.schema.json")
        let schema = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as! [String: Any]
        let properties = schema["properties"] as! [String: [String: Any]]
        for (key, spec) in properties where key != "$schema" {
            let value = spec["type"] as? String == "boolean" ? "true" : "1"
            do { _ = try Send.parseAsRoot(try args("{\"\(key)\": \(value)}")) } catch {
                XCTAssertFalse(Send.message(for: error).contains("Unknown option"), key)
            }
        }
    }
}
