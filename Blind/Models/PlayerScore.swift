//
//  PlayerScore.swift
//  Blind
//
//  Created by Alex on 2/20/26.
//

import Foundation
import SwiftData

@Model
final class PlayerScore {
    var player: Player
    var tournament: Tournament?
    var score: [Int]
    var total: Int { score.reduce(0, +) }
    
    init(player: Player) {
        self.player = player
        self.score = [0, 0, 0, 0]
    }
    
    func setScore(score: Int, for play: Int) {
        self.score[play] = score
    }
    
    var description: String { "player: \(player.description), score: \(score)\n"}
}
