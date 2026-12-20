import AppKit
import ArgumentParser
import UserNotifications

private func describe(_ content: UNNotificationContent, id: String, date: Date?) -> [String: Any] {
    var item: [String: Any] = ["id": id, "title": content.title, "subtitle": content.subtitle, "body": content.body, "group": content.threadIdentifier]
    item["date"] = date.map { ISO8601DateFormatter().string(from: $0) }
    return item
}

struct SenderOption: ParsableArguments {
    @Option(name: [.customShort("n"), .long], help: "Act as this sender.") var sender: String?

    func validate() throws {
        if let sender { try validateSenderName(sender) }
    }

    func become() throws {
        if let sender { try Senders.become(sender) }
    }
}

struct List: AsyncParsableCommand {
    static let configuration = CommandConfiguration(abstract: "List pending and delivered notifications.")
    @Flag(help: "Only scheduled notifications.") var pending = false
    @Flag(help: "Only delivered notifications.") var delivered = false
    @Flag(name: .shortAndLong, help: "Print JSON.") var json = false
    @OptionGroup var sender: SenderOption

    func run() async throws {
        try sender.become()
        let center = try notificationCenter()
        let both = pending == delivered
        let waiting = pending || both ? await center.pendingNotificationRequests().map { describe($0.content, id: $0.identifier, date: ($0.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate()) } : []
        let shown = delivered || both ? await center.deliveredNotifications().map { describe($0.request.content, id: $0.request.identifier, date: $0.date) } : []
        if json { return printJSON(["pending": waiting, "delivered": shown]) }
        for (state, items) in [("pending", waiting), ("delivered", shown)] {
            for item in items { print("\(state)\t\(item["id"] ?? "")\t\(item["title"] ?? "")") }
        }
    }
}

struct Remove: AsyncParsableCommand {
    static let configuration = CommandConfiguration(commandName: "remove", abstract: "Remove notifications.", aliases: ["rm"])
    @Argument(help: "IDs to remove.") var ids: [String] = []
    @Flag(help: "Only scheduled notifications.") var pending = false
    @Flag(help: "Only delivered notifications.") var delivered = false
    @Flag(help: "Remove everything in scope.") var all = false
    @OptionGroup var sender: SenderOption

    func validate() throws {
        if ids.isEmpty == !all { throw ValidationError("give IDs or --all") }
    }

    func run() async throws {
        try sender.become()
        let center = try notificationCenter()
        let both = pending == delivered
        if pending || both {
            all ? center.removeAllPendingNotificationRequests() : center.removePendingNotificationRequests(withIdentifiers: ids)
            _ = await center.pendingNotificationRequests()
        }
        if delivered || both {
            all ? center.removeAllDeliveredNotifications() : center.removeDeliveredNotifications(withIdentifiers: ids)
            _ = await center.deliveredNotifications()
        }
    }
}

struct Badge: AsyncParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Set the app badge without sending a notification.")
    @Argument(help: "Badge number; 0 clears it.") var count: Int
    @OptionGroup var sender: SenderOption

    func validate() throws {
        if count < 0 { throw ValidationError("the badge must be 0 or more") }
    }

    func run() async throws {
        try sender.become()
        let center = try notificationCenter()
        try await ensureAuthorized(center)
        try await center.setBadgeCount(count)
    }
}

struct Auth: AsyncParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Ask for notification permission.")
    @Flag(help: "Skip the prompt and deliver quietly to Notification Center.") var provisional = false

    func run() async throws {
        try await ensureAuthorized(try notificationCenter(), provisional: provisional)
    }
}

struct Status: AsyncParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Show this app's notification settings.", aliases: ["doctor"])
    @Flag(name: .shortAndLong, help: "Print JSON.") var json = false
    @OptionGroup var sender: SenderOption

    private func name(_ setting: UNNotificationSetting) -> String {
        switch setting {
        case .enabled: "enabled"
        case .disabled: "disabled"
        default: "unsupported"
        }
    }

    func run() async throws {
        try sender.become()
        let center = try notificationCenter()
        let settings = await center.notificationSettings()
        let authorization = switch settings.authorizationStatus {
        case .authorized: "authorized"
        case .denied: "denied"
        case .provisional: "provisional"
        default: "not determined"
        }
        let previews = switch settings.showPreviewsSetting {
        case .always: "always"
        case .whenAuthenticated: "when unlocked"
        default: "never"
        }
        let style = switch settings.alertStyle {
        case .alert: "alert"
        case .banner: "banner"
        default: "none"
        }
        let report: [String: String] = [
            "version": version, "bundle": Bundle.main.bundleIdentifier ?? "", "authorization": authorization,
            "alertStyle": style, "alert": name(settings.alertSetting), "sound": name(settings.soundSetting),
            "badge": name(settings.badgeSetting), "notificationCenter": name(settings.notificationCenterSetting),
            "lockScreen": name(settings.lockScreenSetting), "timeSensitive": name(settings.timeSensitiveSetting),
            "critical": name(settings.criticalAlertSetting), "scheduledDelivery": name(settings.scheduledDeliverySetting),
            "showPreviews": previews, "directMessages": name(settings.directMessagesSetting),
            "contentExtensions": center.supportsContentExtensions ? "supported" : "unsupported",
        ]
        if json { return printJSON(report) }
        report.sorted { $0.key < $1.key }.forEach { print("\($0.key): \($0.value)") }
    }
}

struct OpenSettings: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "settings", abstract: "Open System Settings > Notifications.")

    func run() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension")!)
    }
}
