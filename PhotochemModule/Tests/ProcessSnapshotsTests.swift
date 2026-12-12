import Foundation
import PhotochemCore
@testable import PhotochemModule
import SwiftData
import Testing

@MainActor
struct ProcessSnapshotsTests {
    @Test
    func reusesMatchingContentAndKeepsChangedProcessSeparate() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let snapshots = ProcessSnapshots(modelContext: context)
        let original = try process(id: "first", date: "2026-01-01", seconds: "3:00")
        let sameContent = try process(id: "other", date: "2026-12-01", seconds: "3:00")
        let changed = try process(id: "first", date: "2026-01-01", seconds: "3:30")

        let first = try snapshots.snapshot(for: original)
        let reused = try snapshots.snapshot(for: sameContent)
        let second = try snapshots.snapshot(for: changed)

        #expect(first.snapshotID == reused.snapshotID)
        #expect(first.snapshotID != second.snapshotID)
        #expect(first.hasSameContent(as: original))
        #expect(second.hasSameContent(as: changed))
    }

    @Test
    func transfersSnapshotAndPreservesItOnRepeatImport() throws {
        let source = try makeContainer()
        let context = source.mainContext
        let original = try process(id: "first", date: "2026-01-01", seconds: "3:00")
        let snapshot = try ProcessSnapshots(modelContext: context).snapshot(for: original)
        let kit = ChemistryKit(processID: original.id, processName: original.name, mixedAt: .now)
        kit.process = snapshot
        context.insert(kit)
        try context.save()

        let data = try makeTransfer(context, config: TestConfig(processes: [])).exportHistory()
        let destination = try makeContainer()
        let transfer = makeTransfer(destination.mainContext, config: TestConfig(processes: []))
        _ = try transfer.importHistory(data)
        _ = try transfer.importHistory(data)

        let restored = try #require(destination.mainContext.fetch(FetchDescriptor<ChemistryKit>()).first)
        #expect(restored.process?.hasSameContent(as: original) == true)
        #expect(try destination.mainContext.fetchCount(FetchDescriptor<DevelopmentProcess>()) == 1)
    }

    @Test
    func migratesExistingKitAndLegacyImport() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let original = try process(id: "first", date: "2026-01-01", seconds: "3:00")
        let config = TestConfig(processes: [original])
        let existing = ChemistryKit(processID: original.id, processName: original.name, mixedAt: .now)
        context.insert(existing)
        try context.save()

        try ProcessSnapshots(modelContext: context).migrateKits(using: config)
        let kit = ChemistryKitDTO(
            id: UUID(), processID: original.id, processName: original.name, mixedAt: .now, archivedAt: nil
        )
        let archive = HistoryTransferData(kits: [kit], sessions: [], films: [], stages: [])
        let data = try JSONEncoder().encode(archive)
        _ = try makeTransfer(context, config: config).importHistory(data)

        let kits = try context.fetch(FetchDescriptor<ChemistryKit>())
        #expect(kits.count == 2)
        #expect(kits.allSatisfy { $0.process?.hasSameContent(as: original) == true })
        #expect(try context.fetchCount(FetchDescriptor<DevelopmentProcess>()) == 1)
    }

    @Test
    func migrationRollsBackWhenAProcessIsMissing() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let original = try process(id: "first", date: "2026-01-01", seconds: "3:00")
        let valid = ChemistryKit(processID: original.id, processName: original.name, mixedAt: .now)
        let missing = ChemistryKit(processID: "missing", processName: "Missing", mixedAt: .now)
        context.insert(valid)
        context.insert(missing)
        try context.save()

        #expect(throws: ProcessMigrationError.self) {
            try ProcessSnapshots(modelContext: context).migrateKits(using: TestConfig(processes: [original]))
        }

        let kits = try context.fetch(FetchDescriptor<ChemistryKit>())
        #expect(kits.count == 2)
        #expect(kits.allSatisfy { $0.process == nil })
        #expect(try context.fetchCount(FetchDescriptor<DevelopmentProcess>()) == 0)
        #expect(!context.hasChanges)
    }

    @Test
    func rejectsLegacyImportWhenProcessIsMissing() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let kit = ChemistryKitDTO(
            id: UUID(), processID: "missing", processName: "Missing", mixedAt: .now, archivedAt: nil
        )
        let archive = HistoryTransferData(kits: [kit], sessions: [], films: [], stages: [])
        let data = try JSONEncoder().encode(archive)

        #expect(throws: HistoryTransferError.invalidData) {
            try makeTransfer(context, config: TestConfig(processes: [])).importHistory(data)
        }
        #expect(try context.fetchCount(FetchDescriptor<ChemistryKit>()) == 0)
        #expect(!context.hasChanges)
    }

    @Test
    func snapshotSurvivesReopeningStore() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "snapshots.store")
        let original = try process(id: "first", date: "2026-01-01", seconds: "3:00")

        do {
            let container = try makeContainer(url: url)
            let snapshot = try ProcessSnapshots(modelContext: container.mainContext).snapshot(for: original)
            let kit = ChemistryKit(processID: original.id, processName: original.name, mixedAt: .now)
            kit.process = snapshot
            container.mainContext.insert(kit)
            try container.mainContext.save()
        }

        let reopened = try makeContainer(url: url)
        let kit = try #require(reopened.mainContext.fetch(FetchDescriptor<ChemistryKit>()).first)
        let expected = try process(id: "first", date: "2026-01-01", seconds: "3:00")
        #expect(kit.process?.hasSameContent(as: expected) == true)
    }

    @Test
    func existingKitKeepsItsTimesWhenProcessChanges() throws {
        let container = try makeContainer()
        let snapshots = ProcessSnapshots(modelContext: container.mainContext)
        let original = try process(id: "first", date: "2026-01-01", seconds: "3:00")
        let changed = try process(id: "first", date: "2026-02-01", seconds: "3:30")
        let oldKit = ChemistryKit(processID: original.id, processName: original.name, mixedAt: .now)
        oldKit.process = try snapshots.snapshot(for: original)
        let newKit = ChemistryKit(processID: changed.id, processName: changed.name, mixedAt: .now)
        newKit.process = try snapshots.snapshot(for: changed)

        let oldProcess = try #require(oldKit.process)
        let newProcess = try #require(newKit.process)
        let oldTimes = try TimeCalculator.stageTimes(process: oldProcess, currentMileage: 0, filmsInTank: 1)
        let newTimes = try TimeCalculator.stageTimes(process: newProcess, currentMileage: 0, filmsInTank: 1)
        #expect(oldTimes.first?.seconds == 180)
        #expect(newTimes.first?.seconds == 210)
    }

    private func process(id: String, date: String, seconds: String) throws -> DevelopmentProcess {
        let json = """
        {"schema_version":2,"updated_at":"\(date)","id":"\(id)","name":"Process",
         "capacity_films":8,"shelf_life_days":30,
         "stages":[{"id":"dev","name":"Developer","time":"\(seconds)"}]}
        """
        return try ConfigParser.parseProcess(Data(json.utf8))
    }

    private func makeTransfer(_ context: ModelContext, config: ConfigService) -> HistoryTransfer {
        HistoryTransfer(
            modelContext: context,
            configService: config,
            processSnapshots: ProcessSnapshots(modelContext: context)
        )
    }

    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: ChemistryKit.self,
            DevelopmentSession.self,
            FilmRecord.self,
            StageSnapshot.self,
            DevelopmentProcess.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    private func makeContainer(url: URL) throws -> ModelContainer {
        try ModelContainer(
            for: ChemistryKit.self,
            DevelopmentSession.self,
            FilmRecord.self,
            StageSnapshot.self,
            DevelopmentProcess.self,
            configurations: ModelConfiguration(url: url)
        )
    }
}

@MainActor
private final class TestConfig: ConfigService {
    let config: ProcessConfig

    init(processes: [DevelopmentProcess]) {
        config = ProcessConfig(processes: processes)
    }

    func process(id: String) -> DevelopmentProcess? { config.processes.first { $0.id == id } }
    func availableProcesses() -> [DevelopmentProcess] { config.processes }
    func refreshFromRemote() async -> ConfigRefreshResult { .upToDate }
    func resetToBundled() {}
}
