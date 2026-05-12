//
//  Player.swift
//  Blind
//
//  Created by Alex on 2/20/26.
//

import Foundation
import SwiftData

@Model
final class Player {
    @Attribute(.unique) var name: String
    var teams: [Team] = []
    var rating: Float
    var ratingString: String {
        if rating.truncatingRemainder(dividingBy: 0.5) == 0 {
            "\(rating)"
        } else {
            "\(rating - 0.25)*"
        }
    }
    
    init(name: String, rating: Float) {
        self.name = name
        self.rating = rating
    }
    
    var description: String { name }
}
