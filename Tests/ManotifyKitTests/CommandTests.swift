import XCTest
@testable import ManotifyKit

final class CommandTests: XCTestCase {
    func testSenderOption() throws {
        XCTAssertEqual((try Manotify.parseAsRoot(["list", "-n", "ci"]) as? List)?.sender.sender, "ci")
        XCTAssertEqual((try Manotify.parseAsRoot(["rm", "--all", "-n", "ci"]) as? Remove)?.sender.sender, "ci")
        XCTAssertEqual((try Manotify.parseAsRoot(["status", "-n", "ci"]) as? Status)?.sender.sender, "ci")
        for arguments in [["list", "-n", "../evil"], ["rm", "--all", "-n", "a b"], ["status", "-n", ""]] {
            XCTAssertThrowsError(try Manotify.parseAsRoot(arguments), "\(arguments)")
        }
    }
}
