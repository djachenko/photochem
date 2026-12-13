import SwiftUI

struct HistoryTransferSection: View {
    @Bindable var viewModel: SettingsViewModel

    var body: some View {
        Section {
            Button(
                String(localized: .settingsHistoryExport),
                action: viewModel.prepareExport
            )

            Button(String(localized: .settingsHistoryImport)) {
                viewModel.isImporting = true
            }
        } header: {
            Text(String(localized: .settingsHistorySection))
        } footer: {
            if let status = viewModel.transferResult?.statusMessage {
                Text(status)
            }
        }
        .fileExporter(
            isPresented: $viewModel.isExporting,
            document: viewModel.document,
            contentType: .json,
            defaultFilename: "Photochem-history",
            onCompletion: viewModel.finishExport
        )
        .fileImporter(
            isPresented: $viewModel.isImporting,
            allowedContentTypes: [.json],
            onCompletion: viewModel.finishImport
        )
        .alert(viewModel.transferResult?.alertTitle ?? "", isPresented: transferAlert) {
            Button(String(localized: .settingsOk), role: .cancel) {}
        } message: {
            if let message = viewModel.transferResult?.alertMessage {
                Text(message)
            }
        }
    }

    private var transferAlert: Binding<Bool> {
        Binding(
            get: { viewModel.transferResult?.alertTitle != nil },
            set: { if !$0 { viewModel.transferResult = nil } }
        )
    }
}
