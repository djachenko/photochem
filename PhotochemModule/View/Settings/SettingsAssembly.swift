import JustKittenDI
import Swinject
import SwinjectAutoregistration

struct SettingsAssembly: Assembly {
    func assemble(container: Container) {
        container.autoregister(SettingsView.init)
        container.autoregisterOnMain(SettingsViewModel.init)
    }
}
