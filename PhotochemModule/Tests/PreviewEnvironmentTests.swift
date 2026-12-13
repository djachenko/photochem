@testable import PhotochemModule
import Testing

/// Засев превью-хранилища не должен ходить в `resolver`, пока тот ещё собирается:
/// рекурсивный `dispatch_once` роняет каждое превью.
@MainActor
struct PreviewEnvironmentTests {
    @Test("Preview seeding avoids resolver recursion")
    func seededStoreIsReachable() {
        #expect(PreviewEnvironment.session.kit == PreviewEnvironment.kit)
    }
}
