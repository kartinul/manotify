import XCTest
@testable import ManotifyKit

final class HelpTests: XCTestCase {
    func testColorDefaultsReadAsNames() {
        XCTAssertEqual(RGBA(red: 1, green: 1, blue: 1).defaultValueDescription, "white")
        XCTAssertEqual(RGBA(argument: "near-black")?.defaultValueDescription, "near-black")
        XCTAssertEqual(RGBA(argument: "123456")?.defaultValueDescription, "123456")
    }

    func testHelpShowsReadablePlaceholdersAndExitCodes() {
        let send = Send.helpMessage(columns: 1000)
        XCTAssertTrue(send.contains("--symbol <symbol>"))
        XCTAssertTrue(send.contains("(default: white)"))
        XCTAssertTrue(send.contains("(default: near-black)"))
        XCTAssertTrue(Manotify.helpMessage().contains("64 bad usage"))
    }
}
