import Foundation
import JustKitten
import PhotochemCore
import SwiftData

struct HistoryImportReport: Equatable {
    let kits: HistoryImportCount
    let sessions: HistoryImportCount
    let films: HistoryImportCount
    let stages: HistoryImportCount
}

struct HistoryImportCount: Equatable {
    let added: Int
    let skipped: Int
}

enum HistoryTransferError: Error, Equatable {
    case invalidData
    case unsavedChanges
}

struct HistoryTransfer {
    let modelContext: ModelContext
    let configService: ConfigService
    let processSnapshots: ProcessSnapshots

    private let encoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [
            .prettyPrinted,
            .sortedKeys,
        ]

        return encoder
    }()

    private let decoder = JSONDecoder()

    func exportHistory() throws -> Data {
        let transferData = HistoryTransferData(
            kits: try modelContext.fetch(FetchDescriptor<ChemistryKit>())
                .map { ChemistryKitDTO(model: $0) },
            sessions: try modelContext.fetch(FetchDescriptor<DevelopmentSession>())
                .map { DevelopmentSessionDTO(model: $0) },
            films: try modelContext.fetch(FetchDescriptor<FilmRecord>())
                .map { FilmRecordDTO(model: $0) },
            stages: try modelContext.fetch(FetchDescriptor<StageSnapshot>())
                .map { StageSnapshotDTO(model: $0) },
            snapshots: try modelContext.fetch(FetchDescriptor<DevelopmentProcess>())
                .map { ProcessSnapshotDTO(model: $0) }
        )

        return try encoder.encode(transferData)
    }

    func importHistory(_ data: Data) throws -> HistoryImportReport {
        let transferData = try decoder.decode(HistoryTransferData.self, from: data)

        guard !modelContext.hasChanges else {
            throw HistoryTransferError.unsavedChanges
        }

        let localKits = try modelsByID(ChemistryKit.self, id: \.id)
        let localSessions = try modelsByID(DevelopmentSession.self, id: \.id)
        let localSnapshots = try modelsByID(DevelopmentProcess.self, id: \.snapshotID)

        let snapshotDTOs = try validatedSnapshots(transferData, localSnapshots: localSnapshots)

        let filmIDs = Set(try modelContext.fetch(FetchDescriptor<FilmRecord>()).map(\.id))
        let stageIDs = Set(try modelContext.fetch(FetchDescriptor<StageSnapshot>()).map(\.id))

        try validate(
            transferData,
            localKitIDs: Set(localKits.keys),
            localSessionIDs: Set(localSessions.keys)
        )

        let report: HistoryImportReport

        let autosave = modelContext.autosaveEnabled
        modelContext.autosaveEnabled = false
        defer { modelContext.autosaveEnabled = autosave }

        do {
            let snapshots = try importSnapshots(snapshotDTOs, existing: localSnapshots)

            let (kits, kitCount) = try importKits(
                transferData.kits,
                existing: localKits,
                snapshots: snapshots
            )

            let (sessions, sessionCount) = try importSessions(
                transferData.sessions,
                existing: localSessions,
                kits: kits
            )

            let children = importChildren(
                transferData,
                sessions: sessions,
                filmIDs: filmIDs,
                stageIDs: stageIDs
            )

            report = HistoryImportReport(
                kits: kitCount,
                sessions: sessionCount,
                films: children.films,
                stages: children.stages
            )

            if modelContext.hasChanges {
                try modelContext.save()
            }
        } catch {
            modelContext.rollback()

            throw error
        }

        return report
    }
}

private extension HistoryTransfer {
    func importKits(
        _ dtos: [ChemistryKitDTO],
        existing: [UUID: ChemistryKit],
        snapshots: [UUID: DevelopmentProcess]
    ) throws -> (kits: [UUID: ChemistryKit], count: HistoryImportCount) {
        var kits = existing
        let newDTOs = dtos.filter { existing[$0.id] == nil }

        try newDTOs.forEach { dto in
            let kit = ChemistryKit(dto: dto)

            if let id = dto.snapshotID {
                kit.process = snapshots[id]
            } else {
                guard let process = configService.process(id: dto.processID) else {
                    throw HistoryTransferError.invalidData
                }

                kit.process = try processSnapshots.snapshot(for: process)
            }

            modelContext.insert(kit)
            kits[kit.id] = kit
        }

        return (
            kits,
            HistoryImportCount(
                added: newDTOs.count,
                skipped: dtos.count - newDTOs.count
            )
        )
    }

    func importSessions(
        _ dtos: [DevelopmentSessionDTO],
        existing: [UUID: DevelopmentSession],
        kits: [UUID: ChemistryKit]
    ) throws -> (sessions: [UUID: DevelopmentSession], count: HistoryImportCount) {
        var sessions = existing

        let newDTOs = dtos.filter { existing[$0.id] == nil }

        try newDTOs.forEach { dto in
            guard let status = SessionStatus(rawValue: dto.statusRaw) else {
                throw HistoryTransferError.invalidData
            }

            let session = DevelopmentSession(dto: dto, status: status)

            modelContext.insert(session)
            session.kit = dto.kitID.flatMap { kits[$0] }
            sessions[session.id] = session
        }

        return (
            sessions,
            HistoryImportCount(
                added: newDTOs.count,
                skipped: dtos.count - newDTOs.count
            )
        )
    }

    func importChildren(
        _ data: HistoryTransferData,
        sessions: [UUID: DevelopmentSession],
        filmIDs: Set<UUID>,
        stageIDs: Set<UUID>
    ) -> (films: HistoryImportCount, stages: HistoryImportCount) {
        let newFilms = data.films.filter { !filmIDs.contains($0.id) }
        let newStages = data.stages.filter { !stageIDs.contains($0.id) }

        newFilms.forEach { dto in
            let film = FilmRecord(dto: dto)

            modelContext.insert(film)
            film.session = dto.sessionID.flatMap { sessions[$0] }
        }

        newStages.forEach { dto in
            let stage = StageSnapshot(dto: dto)

            modelContext.insert(stage)
            stage.session = dto.sessionID.flatMap { sessions[$0] }
        }

        return (
            films: HistoryImportCount(
                added: newFilms.count,
                skipped: data.films.count - newFilms.count
            ),
            stages: HistoryImportCount(
                added: newStages.count,
                skipped: data.stages.count - newStages.count
            )
        )
    }

    func validatedSnapshots(
        _ transferData: HistoryTransferData,
        localSnapshots: [UUID: DevelopmentProcess]
    ) throws -> [ProcessSnapshotDTO] {
        let snapshots = transferData.snapshots ?? []
        let availableIDs = Set(snapshots.map(\.id)).union(localSnapshots.keys)
        let referencedIDs = Set(transferData.kits.compactMap(\.snapshotID))

        guard snapshots.isDistinct(by: \.id),
              snapshots.allSatisfy({ isValidProcess($0) }),
              referencedIDs.isSubset(of: availableIDs) else {
            throw HistoryTransferError.invalidData
        }

        return snapshots
    }

    func isValidProcess(_ snapshot: ProcessSnapshotDTO) -> Bool {
        guard snapshot.capacityFilms >= 1, snapshot.shelfLifeDays >= 1,
              snapshot.preAlertSeconds.map({ $0 >= 1 }) ?? true,
              !snapshot.stages.isEmpty,
              snapshot.stages.isDistinct(by: \.id) else {
            return false
        }

        return snapshot.stages.allSatisfy { stage in
            guard stage.preAlertOverrideSeconds.map({ $0 >= 1 }) ?? true else { return false }

            switch stage.timing {
                case .fixed(let seconds):
                    return seconds >= 0
                case .byFilm(let ranges):
                    let sorted = ranges.sorted { $0.films.lowerBound < $1.films.lowerBound }
                    var upperBound = 0

                    for range in sorted {
                        guard upperBound < snapshot.capacityFilms,
                              range.films.lowerBound == upperBound + 1,
                              range.films.upperBound <= snapshot.capacityFilms,
                              range.seconds >= 0 else { return false }
                        upperBound = range.films.upperBound
                    }

                    return upperBound == snapshot.capacityFilms
            }
        }
    }

    func importSnapshots(
        _ dtos: [ProcessSnapshotDTO],
        existing: [UUID: DevelopmentProcess]
    ) throws -> [UUID: DevelopmentProcess] {
        var snapshots = existing

        try dtos.forEach { dto in
            if let existing = snapshots[dto.id] {
                guard existing.hasSameContent(as: dto.makeProcess()) else { throw HistoryTransferError.invalidData }

                return
            }

            let process = dto.makeProcess()

            snapshots[dto.id] = try processSnapshots.snapshot(for: process)
        }

        return snapshots
    }

    func validate(
        _ transferData: HistoryTransferData,
        localKitIDs: Set<UUID>,
        localSessionIDs: Set<UUID>
    ) throws {
        let kitIDs = Set(transferData.kits.map(\.id))
        let sessionIDs = Set(transferData.sessions.map(\.id))

        guard transferData.kits.isDistinct(by: \.id),
              transferData.sessions.isDistinct(by: \.id),
              transferData.films.isDistinct(by: \.id),
              transferData.stages.isDistinct(by: \.id),
              transferData.sessions.allSatisfy({ session in
                  SessionStatus(rawValue: session.statusRaw) != nil &&
                  session.kitID.map { kitIDs.contains($0) || localKitIDs.contains($0) } ?? false
              }),
              transferData.films.allSatisfy({ film in
                  film.sessionID.map { sessionIDs.contains($0) || localSessionIDs.contains($0) } ?? false
              }),
              transferData.stages.allSatisfy({ stage in
                  stage.sessionID.map { sessionIDs.contains($0) || localSessionIDs.contains($0) } ?? false
              }) else {
            throw HistoryTransferError.invalidData
        }
    }

    func modelsByID<Model: PersistentModel>(
        _ type: Model.Type,
        id: KeyPath<Model, UUID>
    ) throws -> [UUID: Model] {
        let models = try modelContext.fetch(FetchDescriptor<Model>())

        return Dictionary(uniqueKeysWithValues: models.map { ($0[keyPath: id], $0) })
    }
}
