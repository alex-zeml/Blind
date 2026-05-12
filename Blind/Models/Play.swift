//
//  Play.swift
//  Blind
//
//  Created by Alex on 2/21/26.
//

import Foundation
import SwiftData

@Model
final class Play {
    var tournament: Tournament?
    @Relationship(deleteRule: .cascade, inverse: \Court.play)
    var courts: [Court]
    
    init(courts: [Court]) {
        self.courts = courts
    }
    
    var description: String {
        let c = courts.map{$0.description}.joined(separator: ",")
        return "[Play]:(\(c))\n"
    }
}
