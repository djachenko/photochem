import SwiftData
import SwiftUI
import Swinject
import SwinjectAutoregistration

@MainActor
public final class PhotochemModule {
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
                    Text("Не удалось обновить журнал")
                        .font(.headline)
                    Text(migrationError)
                    Button("Повторить") { migrate() }
                    Button("Открыть журнал") { isReady = true }
                }
                .padding()
            } else {
                ProgressView()
            }
        }
        .task { migrate() }
    }

    private func migrate() {
        do {
            try snapshots.migrateKits(using: config)
            migrationError = nil
            isReady = true
        } catch ProcessMigrationError.missingProcess(let id) {
            migrationError = "Не найден процесс: \(id). Соответствующие комплекты нельзя использовать для проявки."
        } catch {
            migrationError = "Не удалось обновить комплекты. \(error.localizedDescription)"
        }
    }
}
