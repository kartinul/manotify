import XCTest
@testable import ManotifyKit

final class SenderTests: XCTestCase {
    func testSenderNameIgnoresCase() {
        XCTAssertEqual(Senders.existingName("Claude", in: ["ci", "claude"]), "claude")
        XCTAssertEqual(Senders.existingName("new", in: ["ci"]), "new")
    }

    func testRmTakesSeveralNames() throws {
        XCTAssertEqual((try SenderCommand.Rm.parseAsRoot(["a", "b"]) as? SenderCommand.Rm)?.names, ["a", "b"])
        XCTAssertThrowsError(try SenderCommand.Rm.parseAsRoot(["a", "../evil"]))
        XCTAssertThrowsError(try SenderCommand.Rm.parseAsRoot([]))
    }
}
