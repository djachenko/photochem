import Appa
import SwiftData
import SwiftUI
import Swinject
import SwinjectAutoregistration

@MainActor
public final class PhotochemModule: AppaModule {
    public static let title = "Photochem"
    public static let symbol = "flask"

    private let assembler: Assembler

    public init() {
        assembler = Assembler([
            SystemAssembly(),
            AppAssembly(),
            ModelAssembly(),
            KitListAssembly(),
            KitDetailAssembly(),
            NewSessionAssembly(),
            RunnerAssembly(),
            SettingsAssembly(),
        ])
    }

    public func rootView() -> some View {
        let config = assembler.resolver ~> ConfigService.self
        let snapshots = assembler.resolver ~> ProcessSnapshots.self

        return MigrationView(config: config, snapshots: snapshots) {
            (self.assembler.resolver ~> KitListView.self)
                .sessionRecoveryDialog()
        }
        .modelContainer(assembler.resolver ~> ModelContainer.self)
    }
}

private struct MigrationView<Content: View>: View {
    let config: ConfigService
    let snapshots: ProcessSnapshots
    @ViewBuilder let content: () -> Content

    @State private var migrationError: String?
    @State private var isReady = false

    var body: some View {
        Group {
            if isReady {
                content()
            } else if let migrationError {
                VStack(spacing: 16) {
                    Text(String(localized: .migrationTitle))
                        .font(.headline)
                    Text(migrationError)
                    Button(String(localized: .migrationRetry)) { migrate() }
                    Button(String(localized: .migrationOpenJournal)) { isReady = true }
                }
                .padding()
            } else {
                ProgressView()
            }
        }
        .task { migrate() }
    }
}

private extension MigrationView {
    func migrate() {
        do {
            try snapshots.migrateKits(using: config)
            migrationError = nil
            isReady = true
        } catch ProcessMigrationError.missingProcess(let id) {
            migrationError = String(localized: .migrationMissingProcess(id))
        } catch {
            migrationError = String(localized: .migrationFailed(error.localizedDescription))
        }
    }
}
