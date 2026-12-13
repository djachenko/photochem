nonisolated struct ProcessConfig {
    let processes: [DevelopmentProcess]

    init(processes: [DevelopmentProcess]) {
        self.processes = processes
    }
}
