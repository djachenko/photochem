import Foundation
import UserNotifications

protocol NotificationService: AnyObject {
    func requestAuthorization() async -> Bool
    func scheduleStageAlerts(sessionID: UUID, stageIndex: Int, stageName: String, preAlertAt: Date?, endAt: Date)
    func cancelStageAlerts(sessionID: UUID, stageIndex: Int)
    func cancelAll(sessionID: UUID, stageCount: Int)
}

final class NotificationServiceImpl: NotificationService {
    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter, fileManager: FileManager) {
        self.center = center
        try? NotificationSounds.install(fileManager: fileManager)
    }

    func requestAuthorization() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func scheduleStageAlerts(
        sessionID: UUID,
        stageIndex: Int,
        stageName: String,
        preAlertAt: Date?,
        endAt: Date
    ) {
        if let preAlertAt {
            add(
                identifier: Self.preAlertID(sessionID: sessionID, stageIndex: stageIndex),
                body: String(localized: .notificationPreAlert(stageName)),
                soundName: "sound_pre.caf",
                date: preAlertAt
            )
        }
        add(
            identifier: Self.stageEndID(sessionID: sessionID, stageIndex: stageIndex),
            body: String(localized: .notificationStageEnd(stageName)),
            soundName: "sound_end.caf",
            date: endAt
        )
    }

    func cancelStageAlerts(sessionID: UUID, stageIndex: Int) {
        center.removePendingNotificationRequests(withIdentifiers: [
            Self.preAlertID(sessionID: sessionID, stageIndex: stageIndex),
            Self.stageEndID(sessionID: sessionID, stageIndex: stageIndex),
        ])
    }

    func cancelAll(sessionID: UUID, stageCount: Int) {
        let identifiers = (0..<stageCount).flatMap { stageIndex in
            [
                Self.preAlertID(sessionID: sessionID, stageIndex: stageIndex),
                Self.stageEndID(sessionID: sessionID, stageIndex: stageIndex),
            ]
        }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
}

private extension NotificationServiceImpl {
    func add(identifier: String, body: String, soundName: String, date: Date) {
        let content = UNMutableNotificationContent()
        content.body = body
        content.interruptionLevel = .timeSensitive
        content.sound = UNNotificationSound(named: UNNotificationSoundName(soundName))

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute, .second],
            from: date
        )
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        )
        center.add(request)
    }

    static func preAlertID(sessionID: UUID, stageIndex: Int) -> String {
        "pre-\(sessionID)-\(stageIndex)"
    }

    static func stageEndID(sessionID: UUID, stageIndex: Int) -> String {
        "end-\(sessionID)-\(stageIndex)"
    }
}

nonisolated enum NotificationSounds {
    static func install(fileManager: FileManager, in library: URL = URL.libraryDirectory) throws {
        let directory = library.appending(path: "Sounds", directoryHint: .isDirectory)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)

        for name in ["sound_pre", "sound_end"] {
            guard let source = Bundle.module.url(forResource: name, withExtension: "caf") else {
                throw CocoaError(.fileNoSuchFile)
            }
            let destination = directory.appending(path: source.lastPathComponent)
            try Data(contentsOf: source).write(to: destination, options: .atomic)
        }
    }
}
