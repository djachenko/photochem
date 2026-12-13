import Foundation
import PhotochemCore
@testable import PhotochemModule
import SwiftData
import Testing

@MainActor
struct HistoryTransferTests {
    @Test
    func roundTripAndRepeatImport() throws {
        let source = try makeContainer()
        let context = source.mainContext
        let date = Date(timeIntervalSinceReferenceDate: 700_000_000.125)
        let kit = ChemistryKit(processID: "c41", processName: "C-41", mixedAt: date)
        kit.archivedAt = date.addingTimeInterval(400.25)
        let active = ChemistryKit(processID: "bw", processName: "Black and white", mixedAt: date)
        let aborted = DevelopmentSession(startedAt: date, status: .aborted)
        aborted.finishedAt = date.addingTimeInterval(90.5)
        let completed = DevelopmentSession(startedAt: date.addingTimeInterval(100), status: .completed)
        let film = FilmRecord(orderIndex: 1)
        let otherFilm = FilmRecord(orderIndex: 2)
        let stage = StageSnapshot(
            orderIndex: 0,
            stageID: "dev",
            name: "Developer",
            prepare: "Water",
            tempC: 38,
            plannedSeconds: 195,
            preAlertSeconds: 15
        )
        [kit, active].forEach { context.insert($0) }
        [aborted, completed].forEach { context.insert($0) }
        [film, otherFilm].forEach { context.insert($0) }
        context.insert(stage)
        aborted.kit = kit
        completed.kit = active
        film.session = aborted
        otherFilm.session = completed
        stage.session = aborted
        try context.save()

        let data = try makeTransfer(context).exportHistory()
        let decoded = try JSONDecoder().decode(HistoryTransferData.self, from: data)
        #expect(decoded.kits.count == 2)
        #expect(decoded.sessions.first { $0.id == aborted.id }?.startedAt == date)
        let destination = try makeContainer()
        let transfer = makeTransfer(destination.mainContext)
        #expect(try transfer.importHistory(data) == HistoryImportReport(
            kits: .init(added: 2, skipped: 0), sessions: .init(added: 2, skipped: 0),
            films: .init(added: 2, skipped: 0), stages: .init(added: 1, skipped: 0)
        ))
        let kits = try destination.mainContext.fetch(FetchDescriptor<ChemistryKit>())
        let restored = try #require(kits.first { $0.id == kit.id })
        try checkRestored(restored, sourceKit: kit, session: aborted, film: film, stage: stage, date: date)
        restored.archivedAt = nil
        try destination.mainContext.save()
        #expect(try transfer.importHistory(data) == HistoryImportReport(
            kits: .init(added: 0, skipped: 2), sessions: .init(added: 0, skipped: 2),
            films: .init(added: 0, skipped: 2), stages: .init(added: 0, skipped: 1)
        ))
        #expect(restored.archivedAt == nil && restored.mileage == 1)
    }

    private func checkRestored(
        _ restored: ChemistryKit,
        sourceKit: ChemistryKit,
        session: DevelopmentSession,
        film: FilmRecord,
        stage: StageSnapshot,
        date: Date
    ) throws {
        let restoredSession = try #require(restored.sessions.first)
        let restoredStage = try #require(restoredSession.stages.first)
        #expect(ChemistryKitDTO(model: restored).id == sourceKit.id)
        #expect(restored.processID == sourceKit.processID && restored.processName == sourceKit.processName)
        #expect(restored.mixedAt == date && restored.archivedAt == sourceKit.archivedAt)
        #expect(restored.mileage == 1)
        #expect(restoredSession.id == session.id && restoredSession.status == .aborted)
        #expect(restoredSession.startedAt == session.startedAt && restoredSession.finishedAt == session.finishedAt)
        #expect(restoredSession.films.first?.id == film.id && restoredSession.films.first?.orderIndex == 1)
        #expect(restoredStage.id == stage.id && restoredStage.stageID == stage.stageID)
        #expect(restoredStage.name == stage.name && restoredStage.prepare == stage.prepare)
        #expect(restoredStage.tempC == stage.tempC)
        #expect(restoredStage.orderIndex == 0 && restoredStage.plannedSeconds == 195)
        #expect(restoredStage.preAlertSeconds == 15)
    }

    @Test
    func partialGraphUsesLocalParents() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let kit = ChemistryKit(processID: "local", processName: "Local", mixedAt: .now)
        let session = DevelopmentSession(startedAt: .now, status: .completed)
        context.insert(kit)
        context.insert(session)
        session.kit = kit
        try context.save()
        let kitDTO = ChemistryKitDTO(
            id: kit.id,
            processID: kit.processID,
            processName: "Imported",
            mixedAt: kit.mixedAt,
            archivedAt: kit.archivedAt
        )
        let film = FilmRecordDTO(id: UUID(), orderIndex: 0, sessionID: session.id)
        let data = HistoryTransferData(
            kits: [kitDTO], sessions: [DevelopmentSessionDTO(model: session)], films: [film], stages: []
        )
        let report = try makeTransfer(context).importHistory(JSONEncoder().encode(data))
        #expect(report == HistoryImportReport(
            kits: .init(added: 0, skipped: 1), sessions: .init(added: 0, skipped: 1),
            films: .init(added: 1, skipped: 0), stages: .init(added: 0, skipped: 0)
        ))
        #expect(kit.processName == "Local" && kit.mileage == 1)
        let imported = try #require(context.fetch(FetchDescriptor<FilmRecord>()).first)
        #expect(imported.session === session)
        #expect(try context.fetchCount(FetchDescriptor<ChemistryKit>()) == 1)
    }

    @Test
    func rejectsInvalidInputWithoutChanges() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let transfer = makeTransfer(context)
        let id = UUID()
        let kit = ChemistryKitDTO(id: id, processID: "p", processName: "P", mixedAt: .now, archivedAt: nil)
        let session = DevelopmentSessionDTO(
            id: UUID(), kitID: nil, startedAt: .now, finishedAt: nil, statusRaw: "bad"
        )
        let missingFilm = FilmRecordDTO(id: UUID(), orderIndex: 0, sessionID: id)
        let cases = [
            Data("{".utf8),
            Data("{\"kits\":[{}],\"sessions\":[],\"films\":[],\"stages\":[]}".utf8),
            Data("{\"kits\":[{\"id\":\"bad\"}],\"sessions\":[],\"films\":[],\"stages\":[]}".utf8),
            try JSONEncoder().encode(HistoryTransferData(kits: [kit, kit], sessions: [], films: [], stages: [])),
            try JSONEncoder().encode(HistoryTransferData(kits: [], sessions: [session], films: [], stages: [])),
            try JSONEncoder().encode(
                HistoryTransferData(kits: [], sessions: [], films: [missingFilm], stages: [])
            ),
        ]
        for data in cases {
            #expect(throws: (any Error).self) { try transfer.importHistory(data) }
            #expect(try context.fetchCount(FetchDescriptor<ChemistryKit>()) == 0)
            #expect(try context.fetchCount(FetchDescriptor<FilmRecord>()) == 0)
            #expect(!context.hasChanges)
        }
    }

    @Test
    func rejectsOrphanedRecordsAndInvalidSnapshots() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let existing = ChemistryKit(processID: "local", processName: "Local", mixedAt: .now)
        context.insert(existing)
        try context.save()

        let session = DevelopmentSessionDTO(
            id: UUID(), kitID: nil, startedAt: .now, finishedAt: nil, statusRaw: SessionStatus.completed.rawValue
        )
        let film = FilmRecordDTO(id: UUID(), orderIndex: 0, sessionID: nil)
        let stage = StageSnapshotDTO(
            id: UUID(),
            orderIndex: 0,
            stageID: "dev",
            name: "Developer",
            prepare: nil,
            tempC: nil,
            plannedSeconds: 180,
            preAlertSeconds: 15,
            sessionID: nil
        )
        let invalidStage = ProcessStage(
            id: "dev",
            name: "Developer",
            prepare: nil,
            tempC: nil,
            timing: .byFilm(ranges: [FilmRange(films: 2...3, seconds: 180)]),
            preAlertOverrideSeconds: nil
        )
        let invalidProcesses = [
            DevelopmentProcess(
                id: "empty", name: "Empty", capacityFilms: 3, shelfLifeDays: 30, preAlertSeconds: nil, stages: []
            ),
            DevelopmentProcess(
                id: "gap",
                name: "Gap",
                capacityFilms: 3,
                shelfLifeDays: 30,
                preAlertSeconds: nil,
                stages: [invalidStage]
            ),
        ]
        var archives = [
            HistoryTransferData(kits: [], sessions: [session], films: [], stages: []),
            HistoryTransferData(kits: [], sessions: [], films: [film], stages: []),
            HistoryTransferData(kits: [], sessions: [], films: [], stages: [stage]),
        ]
        archives += invalidProcesses.map {
            HistoryTransferData(
                kits: [], sessions: [], films: [], stages: [], snapshots: [ProcessSnapshotDTO(model: $0)]
            )
        }

        for archive in archives {
            let data = try JSONEncoder().encode(archive)
            #expect(throws: HistoryTransferError.invalidData) { try makeTransfer(context).importHistory(data) }
            #expect(try context.fetchCount(FetchDescriptor<ChemistryKit>()) == 1)
            #expect(try context.fetchCount(FetchDescriptor<DevelopmentProcess>()) == 0)
            #expect(!context.hasChanges)
        }
    }

    @Test
    func preservesUnsavedChanges() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let kit = ChemistryKit(processID: "p", processName: "Unsaved", mixedAt: .now)
        context.insert(kit)
        let data = try JSONEncoder().encode(HistoryTransferData(kits: [], sessions: [], films: [], stages: []))
        #expect(throws: HistoryTransferError.unsavedChanges) {
            try makeTransfer(context).importHistory(data)
        }
        #expect(context.hasChanges && kit.processName == "Unsaved")
        #expect(try context.fetchCount(FetchDescriptor<ChemistryKit>()) == 1)
    }

    @Test
    func persistsToDiskAndReopens() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "history.store")
        let kitID = UUID()
        let sessionID = UUID()
        let date = Date(timeIntervalSinceReferenceDate: 700_000_000.125)
        let data = HistoryTransferData(
            kits: [ChemistryKitDTO(id: kitID, processID: "p", processName: "P", mixedAt: date, archivedAt: date)],
            sessions: [DevelopmentSessionDTO(
                id: sessionID, kitID: kitID, startedAt: date, finishedAt: nil, statusRaw: SessionStatus.aborted.rawValue
            ),
            ],
            films: [FilmRecordDTO(id: UUID(), orderIndex: 0, sessionID: sessionID)],
            stages: []
        )
        do {
            let container = try makeDiskContainer(url: url)
            let encoded = try JSONEncoder().encode(data)
            let report = try makeTransfer(container.mainContext).importHistory(encoded)
            #expect(report == HistoryImportReport(
                kits: .init(added: 1, skipped: 0), sessions: .init(added: 1, skipped: 0),
                films: .init(added: 1, skipped: 0), stages: .init(added: 0, skipped: 0)
            ))
        }
        let reopened = try makeDiskContainer(url: url)
        let kit = try #require(reopened.mainContext.fetch(FetchDescriptor<ChemistryKit>()).first)
        #expect(kit.id == kitID && kit.mixedAt == date && kit.archivedAt == date)
        #expect(kit.mileage == 1 && kit.sessions.first?.id == sessionID)
        #expect(kit.sessions.first?.status == .aborted)
    }

    private func makeTransfer(_ context: ModelContext) -> HistoryTransfer {
        HistoryTransfer(
            modelContext: context,
            configService: TransferTestConfig(),
            processSnapshots: ProcessSnapshots(modelContext: context)
        )
    }

    private func makeDiskContainer(url: URL) throws -> ModelContainer {
        try ModelContainer(
            for: ChemistryKit.self,
            DevelopmentSession.self,
            FilmRecord.self,
            StageSnapshot.self,
            configurations: ModelConfiguration(url: url)
        )
    }

    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: ChemistryKit.self,
            DevelopmentSession.self,
            FilmRecord.self,
            StageSnapshot.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }
}

@MainActor
private final class TransferTestConfig: ConfigService {
    func process(id: String) -> DevelopmentProcess? {
        DevelopmentProcess(
            id: id, name: id, capacityFilms: 10, shelfLifeDays: 30, preAlertSeconds: nil, stages: []
        )
    }

    func availableProcesses() -> [DevelopmentProcess] { [] }
    func refreshFromRemote() async -> ConfigRefreshResult { .upToDate }
    func resetToBundled() {}
}
