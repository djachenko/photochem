//
//  StageSnapshotDTO.swift
//  Photochem
//
//  Created by justin on 12/12/26.
//

import Foundation


struct StageSnapshotDTO: Codable {
    let id: UUID
    let orderIndex: Int
    let stageID: String
    let name: String
    let prepare: String?
    let tempC: Double?
    let plannedSeconds: Int
    let preAlertSeconds: Int
    let sessionID: UUID?
}

extension StageSnapshotDTO {
    init(model: StageSnapshot) {
        self.init(
            id: model.id,
            orderIndex: model.orderIndex,
            stageID: model.stageID,
            name: model.name,
            prepare: model.prepare,
            tempC: model.tempC,
            plannedSeconds: model.plannedSeconds,
            preAlertSeconds: model.preAlertSeconds,
            sessionID: model.session?.id
        )
    }
}
