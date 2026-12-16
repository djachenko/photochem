import Foundation


extension ChemistryKit {
    convenience init(dto: ChemistryKitDTO) {
        self.init(
            processID: dto.processID,
            processName: dto.processName,
            mixedAt: dto.mixedAt
        )

        id = dto.id
        archivedAt = dto.archivedAt
    }
}


extension DevelopmentSession {
    convenience init(dto: DevelopmentSessionDTO, status: SessionStatus) {
        self.init(
            startedAt: dto.startedAt,
            status: status
        )

        id = dto.id
        finishedAt = dto.finishedAt
    }
}


extension FilmRecord {
    convenience init(dto: FilmRecordDTO) {
        self.init(orderIndex: dto.orderIndex)

        id = dto.id
    }
}


extension StageSnapshot {
    convenience init(dto: StageSnapshotDTO) {
        self.init(
            orderIndex: dto.orderIndex,
            stageID: dto.stageID,
            name: dto.name,
            prepare: dto.prepare,
            tempC: dto.tempC,
            plannedSeconds: dto.plannedSeconds,
            preAlertSeconds: dto.preAlertSeconds
        )

        id = dto.id
    }
}
