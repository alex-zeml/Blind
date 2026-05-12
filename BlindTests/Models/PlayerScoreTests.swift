//
//  PlayerScoreTests.swift
//  Blind
//
//  Created by Alex on 3/16/26.
//

@testable import Blind
import Testing

@Suite("PlayerScore Model Tests")
struct PlayerScoreTests {
    
    @Test("PlayerScore initializes with zero scores")
    func initializePlayerScore() {
        let player = Player(name: "Test", rating: 3.0)
        let playerScore = PlayerScore(player: player)
        
        #expect(playerScore.player.name == "Test")
        #expect(playerScore.score == [0, 0, 0, 0])
        #expect(playerScore.total == 0)
    }
    
    @Test("total calculates sum correctly")
    func calculateTotal() {
        let player = Player(name: "Test", rating: 3.0)
        let playerScore = PlayerScore(player: player)
        playerScore.score = [4, 4, 0, 4]
        
        #expect(playerScore.total == 12)
    }
    
    @Test("setScore updates correct play index")
    func setScoreForPlay() {
        let player = Player(name: "Test", rating: 3.0)
        let playerScore = PlayerScore(player: player)
        
        playerScore.setScore(score: 4, for: 0)
        playerScore.setScore(score: 0, for: 1)
        playerScore.setScore(score: 4, for: 2)
        
        #expect(playerScore.score == [4, 0, 4, 0])
        #expect(playerScore.total == 8)
    }
}
