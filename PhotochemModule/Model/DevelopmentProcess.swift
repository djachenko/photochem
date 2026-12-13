import Foundation
import SwiftData

@Model
public final class DevelopmentProcess {
    @Attribute(.unique) public var snapshotID: UUID
    public private(set) var id: String
    public private(set) var name: String
    public private(set) var capacityFilms: Int
    public private(set) var shelfLifeDays: Int
    public private(set) var preAlertSeconds: Int?
    public private(set) var stages: [ProcessStage]

    public init(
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

    public func hasSameContent(as other: DevelopmentProcess) -> Bool {
        name == other.name &&
        capacityFilms == other.capacityFilms &&
        shelfLifeDays == other.shelfLifeDays &&
        preAlertSeconds == other.preAlertSeconds &&
        stages == other.stages
    }
}

public struct ProcessStage: Sendable, Equatable, Codable, Identifiable {
    public let id: String
    public let name: String
    public let prepare: String?
    public let tempC: Double?
    public let timing: StageTiming
    public let preAlertOverrideSeconds: Int?

    public init(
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

public enum StageTiming: Sendable, Equatable, Codable {
    case fixed(seconds: Int)
    case byFilm(ranges: [FilmRange])
}

public struct FilmRange: Sendable, Equatable, Codable {
    public let films: ClosedRange<Int>
    public let seconds: Int

    public init(films: ClosedRange<Int>, seconds: Int) {
        self.films = films
        self.seconds = seconds
    }
}
