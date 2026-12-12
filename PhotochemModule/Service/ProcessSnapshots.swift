import Foundation
import PhotochemCore
import SwiftData

enum ProcessMigrationError: Error {
    case unsavedChanges
    case missingProcess(String)
}

struct ProcessSnapshots {
    let modelContext: ModelContext

    func snapshot(for process: DevelopmentProcess) throws -> DevelopmentProcess {
        let snapshots = try modelContext.fetch(FetchDescriptor<DevelopmentProcess>())

        if let existing = snapshots.first(where: { $0.hasSameContent(as: process) }) {
            return existing
        }

        modelContext.insert(process)
        return process
    }

    func migrateKits(using config: ConfigService) throws {
        guard !modelContext.hasChanges else { throw ProcessMigrationError.unsavedChanges }

        let kits = try modelContext.fetch(FetchDescriptor<ChemistryKit>())
        let autosave = modelContext.autosaveEnabled
        modelContext.autosaveEnabled = false
        defer { modelContext.autosaveEnabled = autosave }

        do {
            try kits.filter { $0.process == nil }
                .forEach {
                    guard let process = config.process(id: $0.processID) else {
                        throw ProcessMigrationError.missingProcess($0.processID)
                    }

                    $0.process = try snapshot(for: process)
                }

            if modelContext.hasChanges {
                try modelContext.save()
            }
        } catch {
            modelContext.rollback()
            throw error
        }
    }
}
