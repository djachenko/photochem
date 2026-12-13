import Foundation
import SwiftData

@MainActor
@Observable
final class KitListViewModel {
    private let modelContext: ModelContext

    var kitPendingDeletion: ChemistryKit?

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func subtitle(for kit: ChemistryKit) -> String {
        guard let process = kit.process else {
            return String(localized: .kitListSubtitleWithoutProcess(kit.mileage))
        }
        return String(localized: .kitListSubtitle(kit.mileage, process.capacityFilms, kit.ageDays))
    }

    func isExpired(_ kit: ChemistryKit) -> Bool {
        guard let process = kit.process else {
            return false
        }

        return kit.ageDays >= process.shelfLifeDays
    }

    func isExhausted(_ kit: ChemistryKit) -> Bool {
        guard let process = kit.process else {
            return false
        }

        return kit.mileage >= process.capacityFilms
    }

    func archive(_ kit: ChemistryKit) {
        kit.archivedAt = .now
        save()
    }

    func unarchive(_ kit: ChemistryKit) {
        kit.archivedAt = nil
        save()
    }

    func confirmDeletion() {
        guard let kit = kitPendingDeletion else {
            return
        }
        modelContext.delete(kit)
        kitPendingDeletion = nil
        save()
    }
}

private extension KitListViewModel {
    func save() {
        try? modelContext.save()
    }
}
