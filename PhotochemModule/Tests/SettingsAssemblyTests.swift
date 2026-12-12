import Foundation
@testable import PhotochemModule
import Testing

@MainActor
struct SettingsAssemblyTests {
    @Test
    func resolvesSettingsDependencies() {
        let resolver = PreviewEnvironment.resolver

        #expect(resolver.resolve(SettingsViewModel.self) != nil)
        #expect(resolver.resolve(SettingsView.self) != nil)
        #expect(resolver.resolve(HistoryTransfer.self) != nil)
        #expect(resolver.resolve(ProcessSnapshots.self) != nil)
    }

    @Test
    func transferResultsReplaceOneAnother() throws {
        let viewModel = try #require(PreviewEnvironment.resolver.resolve(SettingsViewModel.self))

        viewModel.finishExport(.success(URL(fileURLWithPath: "/tmp/history.json")))
        guard case .exported = viewModel.transferResult else {
            Issue.record("Expected export success")
            return
        }

        viewModel.finishImport(.failure(HistoryTransferError.invalidData))
        guard case .failed(.import) = viewModel.transferResult else {
            Issue.record("Expected import failure")
            return
        }

        #expect(viewModel.transferResult?.statusMessage == nil)
        #expect(viewModel.transferResult?.alertMessage != nil)
    }
}
