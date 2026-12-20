import ArgumentParser
import XCTest
@testable import ManotifyKit

final class SendTests: XCTestCase {
    func testValuesMayStartWithDash() throws {
        let send = try Send.parseAsRoot(["-t", "-c red", "-u", "-u", "-b", "-x"]) as! Send
        XCTAssertEqual(send.title, "-c red")
        XCTAssertEqual(send.subtitle, "-u")
        XCTAssertEqual(send.body, "-x")
    }

    func testSubtitleAloneIsRejected() async throws {
        let send = try Send.parseAsRoot(["-u", "only", "-D"]) as! Send
        do { try await send.run(); XCTFail("sent a subtitle alone") } catch is ValidationError {}
    }
}
