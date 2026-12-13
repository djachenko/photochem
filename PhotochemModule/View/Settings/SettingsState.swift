import Foundation

enum SettingsConfigResult {
    case refreshed(ConfigRefreshResult)
    case reset

    var statusMessage: String? {
        switch self {
            case .reset: String(localized: .settingsBundledApplied)
            case .refreshed(.upToDate): String(localized: .settingsConfigUpToDate)
            case .refreshed(.updated): String(localized: .settingsConfigUpdated)
            default: nil
        }
    }

    var failureMessage: String? {
        switch self {
            case .refreshed(.rejected(let reason)): String(localized: .settingsConfigRejected(reason))
            case .refreshed(.serverError(let code)): String(localized: .settingsServerError(code))
            case .refreshed(.unreachable): String(localized: .settingsUnreachable)
            case .refreshed(.insecureURL): String(localized: .settingsInsecureURL)
            default: nil
        }
    }
}

enum HistoryTransferResult {
    case exported
    case imported(HistoryImportReport)
    case failed(HistoryTransferFailure)

    var statusMessage: String? {
        guard case .exported = self else { return nil }

        return String(localized: .settingsHistoryExported)
    }

    var alertTitle: String? {
        switch self {
            case .exported: nil
            case .imported: String(localized: .settingsHistoryImportTitle)
            case .failed: String(localized: .settingsHistoryFailureTitle)
        }
    }

    var alertMessage: String? {
        switch self {
            case .exported:
                nil
            case .imported(let report):
                String(localized: .settingsHistoryImportReport(
                    report.kits.added,
                    report.kits.skipped,
                    report.sessions.added,
                    report.sessions.skipped,
                    report.films.added,
                    report.films.skipped,
                    report.stages.added,
                    report.stages.skipped
                ))
            case .failed(.unsavedChanges):
                String(localized: .settingsHistoryUnsavedChanges)
            case .failed(.export):
                String(localized: .settingsHistoryExportError)
            case .failed(.import):
                String(localized: .settingsHistoryImportError)
        }
    }
}

enum HistoryTransferFailure {
    case unsavedChanges
    case export
    case `import`
}
