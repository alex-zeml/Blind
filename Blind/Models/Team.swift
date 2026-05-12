//
//  Team.swift
//  Blind
//
//  Created by Alex on 2/21/26.
//

import Foundation
import SwiftData

@Model
final class Team {
    var court: Court?
    @Relationship(inverse: \Player.teams)
    var players: [Player]
    
    init(players: [Player]) {
        self.players = players
    }
    
    var description: String {
        let p = players.map{$0.description}.joined(separator: ",")
        return "[Team]:(\(p))"
    }
}
