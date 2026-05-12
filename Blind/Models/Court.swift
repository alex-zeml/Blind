//
//  Court.swift
//  Blind
//
//  Created by Alex on 2/21/26.
//

import Foundation
import SwiftData

@Model
final class Court {
    var play: Play?
    @Relationship(deleteRule: .cascade, inverse: \Team.court)
    var teams: [Team]
    
    init(teams: [Team]) {
        self.teams = teams
    }

    var description: String {
        let t = teams.map{$0.description}.joined(separator: ",")
        return "[Court]:(\(t))"
    }
}

//extension Court: CustomStringConvertible {
//    var description: String { "teams: \(teams)"}
//}
