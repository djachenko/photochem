//
//  FilmRecordDTO.swift
//  Photochem
//
//  Created by justin on 12/12/26.
//

import Foundation


struct FilmRecordDTO: Codable {
    let id: UUID
    let orderIndex: Int
    let sessionID: UUID?
}

extension FilmRecordDTO {
    init(model: FilmRecord) {
        self.init(
            id: model.id,
            orderIndex: model.orderIndex,
            sessionID: model.session?.id
        )
    }
}
