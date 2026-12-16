import Foundation
import SwiftData

@Model
final class DevelopmentProcess {
    @Attribute(.unique) var snapshotID: UUID
    private(set) var id: String
    private(set) var name: String
    private(set) var capacityFilms: Int
    private(set) var shelfLifeDays: Int
    private(set) var preAlertSeconds: Int?
    private(set) var stages: [ProcessStage]

    init(
        id: String,
        name: String,
        capacityFilms: Int,
        shelfLifeDays: Int,
        preAlertSeconds: Int?,
        stages: [ProcessStage]
    ) {
        self.snapshotID = UUID()
        self.id = id
        self.name = name
        self.capacityFilms = capacityFilms
        self.shelfLifeDays = shelfLifeDays
        self.preAlertSeconds = preAlertSeconds
        self.stages = stages
    }

    func hasSameContent(as other: DevelopmentProcess) -> Bool {
        name == other.name &&
        capacityFilms == other.capacityFilms &&
        shelfLifeDays == other.shelfLifeDays &&
        preAlertSeconds == other.preAlertSeconds &&
        stages == other.stages
    }
}

nonisolated struct ProcessStage: Sendable, Equatable, Codable, Identifiable {
    let id: String
    let name: String
    let prepare: String?
    let tempC: Double?
    let timing: StageTiming
    let preAlertOverrideSeconds: Int?

    init(
        id: String,
        name: String,
        prepare: String?,
        tempC: Double?,
        timing: StageTiming,
        preAlertOverrideSeconds: Int?
    ) {
        self.id = id
        self.name = name
        self.prepare = prepare
        self.tempC = tempC
        self.timing = timing
        self.preAlertOverrideSeconds = preAlertOverrideSeconds
    }
}

nonisolated enum StageTiming: Sendable, Equatable, Codable {
    case fixed(seconds: Int)
    case byFilm(ranges: [FilmRange])
}

nonisolated struct FilmRange: Sendable, Equatable, Codable {
    let films: ClosedRange<Int>
    let seconds: Int

    init(films: ClosedRange<Int>, seconds: Int) {
        self.films = films
        self.seconds = seconds
    }
}
