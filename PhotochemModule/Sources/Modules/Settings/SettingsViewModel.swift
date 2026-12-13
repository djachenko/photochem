import Foundation

@MainActor
@Observable
final class SettingsViewModel {
    private let settings: SettingsStore
    private let configService: ConfigService
    private let historyTransfer: HistoryTransfer

    var tankSize: Int {
        didSet { settings.tankSize = tankSize }
    }
    var preAlertSeconds: Int? {
        didSet { settings.preAlertSeconds = preAlertSeconds }
    }
    var remoteURL: String {
        didSet {
            settings.remoteURL = remoteURL
            settings.etags = [:]
        }
    }
    var isRefreshing = false
    var configResult: SettingsConfigResult?
    var document: JSONFile?
    var isExporting = false
    var isImporting = false
    var transferResult: HistoryTransferResult?

    init(settings: SettingsStore, configService: ConfigService, historyTransfer: HistoryTransfer) {
        self.settings = settings
        self.configService = configService
        self.historyTransfer = historyTransfer
        self.tankSize = settings.tankSize
        self.preAlertSeconds = settings.preAlertSeconds
        self.remoteURL = settings.remoteURL
    }

    var processes: [DevelopmentProcess] {
        configService.availableProcesses()
    }

    var lastFetchText: String {
        settings.lastFetchAt.map { $0.formatted(.dateAndTime) } ?? String(localized: .settingsNever)
    }

    func resetToBundled() {
        configService.resetToBundled()
        configResult = .reset
    }

    func refresh() {
        isRefreshing = true

        Task {
            let result = await configService.refreshFromRemote()
            isRefreshing = false

            configResult = .refreshed(result)
        }
    }

    func prepareExport() {
        do {
            document = JSONFile(data: try historyTransfer.exportHistory())

            isExporting = true
        } catch {
            showTransferFailure(error, fallback: .export)
        }
    }

    func finishExport(_ result: Result<URL, Error>) {
        document = nil

        switch result {
            case .success:
                transferResult = .exported
            case .failure(let error):
                showTransferFailure(error, fallback: .export)
        }
    }

    func finishImport(_ result: Result<URL, Error>) {
        do {
            let data = try JSONFile.read(from: result.get())
            let report = try historyTransfer.importHistory(data)

            transferResult = .imported(report)
        } catch {
            showTransferFailure(error, fallback: .import)
        }
    }
}

private extension SettingsViewModel {
    func showTransferFailure(_ error: Error, fallback: HistoryTransferFailure) {
        switch error {
            case HistoryTransferError.unsavedChanges:
                transferResult = .failed(.unsavedChanges)
            default:
                transferResult = .failed(fallback)
        }
    }
}
