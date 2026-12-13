import Foundation
@testable import PhotochemModule
import Testing

struct ConfigParserTests {
    @Test("Canonical process files are valid")
    func parsesCanonicalFiles() throws {
        let files = try FileManager.default
            .contentsOfDirectory(at: Self.configDirectory, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" && $0.lastPathComponent != "index.json" }

        #expect(!files.isEmpty)

        for file in files {
            let process = try ConfigParser.parseProcess(try Data(contentsOf: file))

            #expect(process.id + ".json" == file.lastPathComponent)
        }
    }

    @Test("Index contains file names")
    func parsesIndex() throws {
        let names = try ConfigParser.parseIndex(Data(#"["a.json", "b.json"]"#.utf8))
        #expect(names == ["a.json", "b.json"])
    }

    private static var configDirectory: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()   // Core
            .deletingLastPathComponent()   // Tests
            .deletingLastPathComponent()   // PhotochemModule
            .appendingPathComponent("Resources/Config")
    }

    @Test("Rejects unsupported schema version")
    func rejectsUnsupportedSchemaVersion() {
        #expect(throws: CoreError.unsupportedSchemaVersion(1)) {
            try parse(process(overrides: ["schema_version": 1]))
        }
    }

    @Test("Rejects non-positive limits", arguments: [("capacity_films", 0), ("shelf_life_days", 0)])
    func rejectsNonPositiveLimits(field: String, value: Int) {
        expectValidationFailure(rule: .positiveCapacityAndShelfLife) {
            try parse(process(overrides: [field: value]))
        }
    }

    @Test("Rejects process without stages")
    func rejectsProcessWithoutStages() {
        expectValidationFailure(rule: .nonEmptyStages) {
            try parse(process(stages: []))
        }
    }

    @Test("Rejects duplicate stage IDs")
    func rejectsDuplicateStageIds() {
        expectValidationFailure(rule: .uniqueStageIDs) {
            try parse(process(stages: [fixedStage(), fixedStage()]))
        }
    }

    @Test("Rejects both timings")
    func rejectsBothTimings() {
        expectValidationFailure(rule: .exactlyOneTiming) {
            try parse(process(stages: [
                stage(id: "developer", overrides: ["time": "3:00", "time_by_film": [range(1, 10, "3:00")]]),
            ]))
        }
    }

    @Test("Rejects missing timing")
    func rejectsMissingTiming() {
        expectValidationFailure(rule: .exactlyOneTiming) {
            try parse(process(stages: [stage(id: "developer")]))
        }
    }

    @Test("Rejects malformed time", arguments: ["3:5", "3:60", "195"])
    func rejectsMalformedTime(time: String) {
        expectValidationFailure(rule: .validTimeFormat) {
            try parse(process(stages: [fixedStage(time: time)]))
        }
    }

    @Test("Rejects inverted range")
    func rejectsInvertedRange() {
        expectValidationFailure(rule: .validFilmRange) {
            try parse(process(stages: [byFilmStage([range(5, 1, "3:00")])]))
        }
    }

    @Test("Rejects range below one")
    func rejectsRangeBelowOne() {
        expectValidationFailure(rule: .validFilmRange) {
            try parse(process(stages: [byFilmStage([range(0, 10, "3:00")])]))
        }
    }

    @Test("Rejects range gap")
    func rejectsRangeGap() {
        expectValidationFailure(rule: .contiguousFilmRanges) {
            try parse(process(stages: [byFilmStage([range(1, 5, "3:00"), range(7, 10, "3:30")])]))
        }
    }

    @Test("Rejects range overlap")
    func rejectsRangeOverlap() {
        expectValidationFailure(rule: .contiguousFilmRanges) {
            try parse(process(stages: [byFilmStage([range(1, 5, "3:00"), range(5, 10, "3:30")])]))
        }
    }

    @Test("Rejects range short of capacity")
    func rejectsRangeShortOfCapacity() {
        expectValidationFailure(rule: .contiguousFilmRanges) {
            try parse(process(stages: [byFilmStage([range(1, 9, "3:00")])]))
        }
    }

    @Test("Rejects range beyond capacity")
    func rejectsRangeBeyondCapacity() {
        expectValidationFailure(rule: .contiguousFilmRanges) {
            try parse(process(stages: [byFilmStage([range(1, 12, "3:00")])]))
        }
    }

    @Test("Rejects non-positive stage pre-alert")
    func rejectsNonPositiveStagePreAlert() {
        expectValidationFailure(rule: .positiveStagePreAlert) {
            try parse(process(stages: [fixedStage(overrides: ["pre_alert_seconds": 0])]))
        }
    }

    @Test("Rejects non-positive process pre-alert")
    func rejectsNonPositiveProcessPreAlert() {
        expectValidationFailure(rule: .positiveProcessPreAlert) {
            try parse(process(overrides: ["pre_alert_seconds": 0]))
        }
    }

    @Test("Malformed JSON is rejected")
    func rejectsMalformedJSON() {
        #expect(throws: CoreError.self) {
            try ConfigParser.parseProcess(Data("{ not json".utf8))
        }
    }

    @Test("Single range covers full capacity")
    func acceptsSingleFullRange() throws {
        let parsed = try parse(process(stages: [byFilmStage([range(1, 10, "3:00")])]))
        #expect(parsed.stages[0].timing == .byFilm(ranges: [FilmRange(films: 1...10, seconds: 180)]))
    }

    @Test("Film ranges are sorted")
    func sortsRangesByLowerBound() throws {
        let parsed = try parse(process(stages: [
            byFilmStage([range(9, 10, "3:45"), range(1, 5, "3:15"), range(6, 8, "3:30")]),
        ]))
        #expect(parsed.stages[0].timing == .byFilm(ranges: [
            FilmRange(films: 1...5, seconds: 195),
            FilmRange(films: 6...8, seconds: 210),
            FilmRange(films: 9...10, seconds: 225),
        ]))
    }

    @Test("Process pre-alert is parsed")
    func readsProcessPreAlert() throws {
        let parsed = try parse(process(overrides: ["pre_alert_seconds": 45]))
        #expect(parsed.preAlertSeconds == 45)
    }
}

private extension ConfigParserTests {
    func parse(_ json: [String: Any]) throws -> DevelopmentProcess {
        try ConfigParser.parseProcess(try JSONSerialization.data(withJSONObject: json))
    }

    func expectValidationFailure(
        rule: ConfigValidationRule,
        sourceLocation: SourceLocation = #_sourceLocation,
        _ body: () throws -> DevelopmentProcess
    ) {
        #expect(sourceLocation: sourceLocation) {
            try body()
        } throws: { error in
            guard case .validationFailed(let failedRule, _) = error as? CoreError else {
                return false
            }
            return failedRule == rule
        }
    }

    func process(
        stages: [[String: Any]]? = nil,
        overrides: [String: Any] = [:]
    ) -> [String: Any] {
        var process: [String: Any] = [
            "schema_version": 2,
            "updated_at": "2026-07-04",
            "id": "c41",
            "name": "C-41",
            "capacity_films": 10,
            "shelf_life_days": 42,
            "stages": stages ?? [fixedStage()],
        ]
        process.merge(overrides) { _, override in override }
        return process
    }

    func stage(id: String, overrides: [String: Any] = [:]) -> [String: Any] {
        var stage: [String: Any] = ["id": id, "name": "Этап"]
        stage.merge(overrides) { _, override in override }
        return stage
    }

    func fixedStage(time: String = "3:00", overrides: [String: Any] = [:]) -> [String: Any] {
        stage(id: "wash", overrides: ["time": time].merging(overrides) { _, override in override })
    }

    func byFilmStage(_ table: [[String: Any]]) -> [String: Any] {
        stage(id: "developer", overrides: ["time_by_film": table])
    }

    func range(_ from: Int, _ to: Int, _ time: String) -> [String: Any] {
        ["from": from, "to": to, "time": time]
    }
}
