import XCTest
@testable import ManotifyKit

final class MailboxTests: XCTestCase {
    func testReplyReachesOnlyItsOwnWaiter() throws {
        let first = UUID().uuidString, second = UUID().uuidString, nobody = UUID().uuidString
        defer { Mailbox.close(first) }
        try Mailbox.open(first)
        try Mailbox.open(second)
        XCTAssertNil(Mailbox.take(second))

        let reply = Reply(action: "reply", text: "fix it", data: "x")
        Mailbox.deliver(reply, to: second)
        Mailbox.deliver(reply, to: nobody)
        XCTAssertNil(Mailbox.take(first))
        XCTAssertEqual(Mailbox.take(second), reply)
        XCTAssertNil(Mailbox.take(second))
        XCTAssertFalse(FileManager.default.fileExists(atPath: Mailbox.file(nobody).path))
    }
}
