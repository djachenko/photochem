//
//  HistoryTransferData.swift
//  Photochem
//
//  Created by justin on 12/12/26.
//


struct HistoryTransferData: Codable {
    let kits: [ChemistryKitDTO]
    let sessions: [DevelopmentSessionDTO]
    let films: [FilmRecordDTO]
    let stages: [StageSnapshotDTO]
    var snapshots: [ProcessSnapshotDTO]?
}
