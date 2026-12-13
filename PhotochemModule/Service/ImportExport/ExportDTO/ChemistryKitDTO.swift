//
//  ChemistryKitDTO.swift
//  Photochem
//
//  Created by justin on 12/12/26.
//

import Foundation


struct ChemistryKitDTO: Codable {
    let id: UUID
    let processID: String
    let processName: String
    let mixedAt: Date
    let archivedAt: Date?
    var snapshotID: UUID?
}

extension ChemistryKitDTO {
    init(model: ChemistryKit) {
        self.init(
            id: model.id,
            processID: model.processID,
            processName: model.processName,
            mixedAt: model.mixedAt,
            archivedAt: model.archivedAt,
            snapshotID: model.process?.snapshotID
        )
    }
}
