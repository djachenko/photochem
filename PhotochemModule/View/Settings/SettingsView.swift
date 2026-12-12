import PhotochemCore
import SwiftUI
import SwinjectAutoregistration

struct SettingsView: View {
    @State private var viewModel: SettingsViewModel

    init(viewModel: SettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        Form {
            Section(String(localized: .settingsDevelopmentSection)) {
                Stepper(
                    String(localized: .settingsTankSize(viewModel.tankSize)),
                    value: $viewModel.tankSize,
                    in: 1...10
                )

                Picker(
                    String(localized: .settingsPreAlert),
                    selection: $viewModel.preAlertSeconds
                ) {
                    Text(String(localized: .settingsPreAlertFromConfig))
                        .tag(Int?.none)

                    ForEach([15, 20, 30, 45, 60], id: \.self) { seconds in
                        Text(seconds.formatted())
                            .tag(Int?.some(seconds))
                    }
                }
            }

            Section(String(localized: .settingsProcessesSection)) {
                ForEach(viewModel.processes) { process in
                    NavigationLink(process.name) {
                        ProcessSpecView(process: process)
                    }
                }
            }

            Section {
                LabeledContent(
                    String(localized: .settingsLastFetch),
                    value: viewModel.lastFetchText
                )

                TextField(String(localized: .settingsURL), text: $viewModel.remoteURL)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Button(String(localized: .settingsRefresh)) {
                    viewModel.refresh()
                }
                .disabled(viewModel.isRefreshing)

                Button(String(localized: .settingsResetToBundled)) {
                    viewModel.resetToBundled()
                }
            } header: {
                Text(String(localized: .settingsConfigSection))
            } footer: {
                if let statusMessage = viewModel.configResult?.statusMessage {
                    Text(statusMessage)
                }
            }

            HistoryTransferSection(viewModel: viewModel)
        }
        .navigationTitle(String(localized: .settingsTitle))
        .alert(
            String(localized: .settingsFailureTitle),
            isPresented: Binding(
                get: { viewModel.configResult?.failureMessage != nil },
                set: { if !$0 { viewModel.configResult = nil } }
            )
        ) {
            Button(String(localized: .settingsOk)) {
                viewModel.configResult = nil
            }
        } message: {
            if let failureMessage = viewModel.configResult?.failureMessage {
                Text(failureMessage)
            }
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        PreviewEnvironment.resolver ~> SettingsView.self
    }
}
#endif
