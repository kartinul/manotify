import XCTest
@testable import ManotifyKit

final class SenderTests: XCTestCase {
    func testRmTakesSeveralNames() throws {
        XCTAssertEqual((try SenderCommand.Rm.parseAsRoot(["a", "b"]) as? SenderCommand.Rm)?.names, ["a", "b"])
        XCTAssertThrowsError(try SenderCommand.Rm.parseAsRoot(["a", "../evil"]))
        XCTAssertThrowsError(try SenderCommand.Rm.parseAsRoot([]))
    }
}
