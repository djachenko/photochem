//
//  ProcessSnapshotDTO.swift
//  Photochem
//
//  Created by justin on 12/13/26.
//

import Foundation
import PhotochemCore

struct ProcessSnapshotDTO: Codable {
    let id: UUID
    let sourceID: String
    let name: String
    let capacityFilms: Int
    let shelfLifeDays: Int
    let preAlertSeconds: Int?
    let stages: [ProcessStage]

    init(model: DevelopmentProcess) {
        id = model.snapshotID
        sourceID = model.id
        name = model.name
        capacityFilms = model.capacityFilms
        shelfLifeDays = model.shelfLifeDays
        preAlertSeconds = model.preAlertSeconds
        stages = model.stages
    }

    func makeProcess() -> DevelopmentProcess {
        let result = DevelopmentProcess(
            id: sourceID,
            name: name,
            capacityFilms: capacityFilms,
            shelfLifeDays: shelfLifeDays,
            preAlertSeconds: preAlertSeconds,
            stages: stages
        )
        result.snapshotID = id
        return result
    }
}
