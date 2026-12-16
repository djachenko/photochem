import Foundation
@testable import PhotochemModule
import SwiftData
import Testing

@MainActor
struct KitDetailViewModelTests {
    @Test("Archives and restores a kit")
    func archivesAndRestoresKit() throws {
        let container = try ModelContainer(
            for: ChemistryKit.self,
            DevelopmentProcess.self,
            DevelopmentSession.self,
            FilmRecord.self,
            StageSnapshot.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        let kit = ChemistryKit(processID: "test", processName: "Test", mixedAt: .now)
        context.insert(kit)
        let viewModel = KitDetailViewModel(kit: kit, modelContext: context)

        viewModel.toggleArchived()

        let archived = try #require(ModelContext(container).fetch(FetchDescriptor<ChemistryKit>()).first)
        #expect(archived.archivedAt != nil)

        viewModel.toggleArchived()

        let restored = try #require(ModelContext(container).fetch(FetchDescriptor<ChemistryKit>()).first)
        #expect(restored.archivedAt == nil)
    }
}
