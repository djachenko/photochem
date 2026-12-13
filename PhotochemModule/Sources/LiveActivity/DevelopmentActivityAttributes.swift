import ActivityKit
import Foundation

nonisolated struct DevelopmentActivityAttributes: ActivityAttributes, Sendable {
    nonisolated struct ContentState: Codable, Hashable, Sendable {
        let stageIndex: Int
        let stageName: String
        let phase: String
        let endDate: Date?

        init(stageIndex: Int, stageName: String, phase: String, endDate: Date?) {
            self.stageIndex = stageIndex
            self.stageName = stageName
            self.phase = phase
            self.endDate = endDate
        }
    }

    let processName: String
    let totalStages: Int

    init(processName: String, totalStages: Int) {
        self.processName = processName
        self.totalStages = totalStages
    }
}

nonisolated enum DevelopmentActivityPhase {
    static let preparing = "preparing"
    static let running = "running"
}
