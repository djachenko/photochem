//
//  DevelopmentSessionDTO.swift
//  Photochem
//
//  Created by justin on 12/12/26.
//

import Foundation


struct DevelopmentSessionDTO: Codable {
    let id: UUID
    let kitID: UUID?
    let startedAt: Date
    let finishedAt: Date?
    let statusRaw: String
}

extension DevelopmentSessionDTO {
    init(model: DevelopmentSession) {
        self.init(
            id: model.id,
            kitID: model.kit?.id,
            startedAt: model.startedAt,
            finishedAt: model.finishedAt,
            statusRaw: model.statusRaw
        )
    }
}
