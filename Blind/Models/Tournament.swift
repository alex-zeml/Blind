//
//  Tournament.swift
//  Blind
//
//  Created by Alex on 2/20/26.
//

import Foundation
import SwiftData

@Model
final class Tournament {
    var createdAt: Date = Date()
    var combineDoubles: CombineDoublesType?
    @Relationship(deleteRule: .cascade, inverse: \Play.tournament)
    var plays: [Play] = []
    @Relationship(deleteRule: .cascade, inverse: \PlayerScore.tournament)
    var playerScore: [PlayerScore] = []
    var playerScoreSortedByName: [PlayerScore] {
        playerScore.sorted { $0.player.name < $1.player.name }
    }
    var playerScoreSortedByRating: [PlayerScore] {
        playerScore.sorted { $0.player.rating > $1.player.rating }
    }
    var playerScoreSortedByTotal: [PlayerScore] {
        playerScore.sorted { $0.total > $1.total }
    }
    var isOver: Bool {
        guard plays.count >= 4 else { return false }
        return playerScore.filter({ $0.score[plays.count - 1] == 0 }).count != playerScore.count
    }
    var isFirstMatchPlayed: Bool {
        guard !playerScore.isEmpty, !playerScore[0].score.isEmpty else { return false }
        return playerScore.filter({ $0.score[0] == 0 }).count != playerScore.count
    }
    var winners: [Player]? {
        guard isOver else { return nil }
        let gold = playerScoreSortedByTotal.first?.total
        return playerScore.filter({ $0.total == gold }).map { $0.player }
    }

    init(combineDoubles: CombineDoublesType) {
        self.combineDoubles = combineDoubles
    }
    
    var description: String {
        let p = plays.map{$0.description}.joined(separator: ",")
        let ps = playerScore.map{$0.description}.joined(separator: ",")
        return "[Tournament] plays:\n(\(p))playerScore:\n(\(ps))"
    }
}
