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

    func testHelpAllPrintsEveryCommand() {
        let all = helpAll(columns: 80)
        let commands = ["manotify", "manotify send", "manotify list", "manotify remove", "manotify badge", "manotify sender", "manotify sender add", "manotify sender edit", "manotify sender rm", "manotify sender list", "manotify auth", "manotify status", "manotify settings"]
        for command in commands { XCTAssertTrue(all.contains("=== \(command) ==="), command) }
        XCTAssertEqual(all.components(separatedBy: "USAGE:").count - 1, commands.count)
        XCTAssertTrue(all.contains(Manotify.helpMessage(for: SenderCommand.Add.self, columns: 80).trimmingCharacters(in: .whitespacesAndNewlines)))
        XCTAssertTrue(Manotify.helpMessage().contains("manotify --help-all"))
    }
}
