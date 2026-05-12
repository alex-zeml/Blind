//
//  TournamentTests.swift
//  Blind
//
//  Created by Alex on 3/16/26.
//

@testable import Blind
import Testing
internal import SwiftData

@Suite("Tournament Model Tests")
struct TournamentTests {
    
    @Test("Tournament initializes with correct defaults")
    func initializeTournament() {
        let tournament = Tournament(combineDoubles: .byRating)
        
        #expect(tournament.combineDoubles == .byRating)
        #expect(tournament.plays.isEmpty)
        #expect(tournament.playerScore.isEmpty)
    }
    
    @Test("isOver returns false when less than 4 plays")
    func isOverWithLessThan4Plays() {
        let tournament = Tournament(combineDoubles: .byRating)
        
        #expect(tournament.isOver == false)
    }
    
    @Test("isOver returns false when 4 plays but no scores")
    func isOverWith4PlaysNoScores() {
        let tournament = Tournament(combineDoubles: .byRating)
        // Add 4 empty plays
        for _ in 0..<4 {
            let play = Play(courts: [])
            tournament.plays.append(play)
        }
        
        #expect(tournament.isOver == false)
    }
    
    @Test("isFirstMatchPlayed returns false for empty tournament")
    func isFirstMatchPlayedEmpty() {
        let tournament = Tournament(combineDoubles: .byRating)
        
        #expect(tournament.isFirstMatchPlayed == false)
    }
    
    @Test("winners returns nil when tournament not over")
    func winnersBeforeTournamentOver() {
        let tournament = Tournament(combineDoubles: .byRating)
        
        #expect(tournament.winners == nil)
    }
    
    @Test("playerScoreSortedByName sorts correctly")
    func sortPlayersByName() {
        let tournament = Tournament(combineDoubles: .byRating)
        
        let playerA = Player(name: "Charlie", rating: 3.0)
        let playerB = Player(name: "Alice", rating: 3.5)
        let playerC = Player(name: "Bob", rating: 4.0)
        
        let scoreA = PlayerScore(player: playerA)
        let scoreB = PlayerScore(player: playerB)
        let scoreC = PlayerScore(player: playerC)
        
        tournament.playerScore = [scoreA, scoreB, scoreC]
        
        let sorted = tournament.playerScoreSortedByName
        
        #expect(sorted[0].player.name == "Alice")
        #expect(sorted[1].player.name == "Bob")
        #expect(sorted[2].player.name == "Charlie")
    }
    
    @Test("playerScoreSortedByRating sorts correctly")
    func sortPlayersByRating() {
        let tournament = Tournament(combineDoubles: .byRating)
        
        let playerA = Player(name: "Alice", rating: 3.0)
        let playerB = Player(name: "Bob", rating: 4.0)
        let playerC = Player(name: "Charlie", rating: 3.5)
        
        let scoreA = PlayerScore(player: playerA)
        let scoreB = PlayerScore(player: playerB)
        let scoreC = PlayerScore(player: playerC)
        
        tournament.playerScore = [scoreA, scoreB, scoreC]
        
        let sorted = tournament.playerScoreSortedByRating
        
        #expect(sorted[0].player.rating == 4.0)
        #expect(sorted[1].player.rating == 3.5)
        #expect(sorted[2].player.rating == 3.0)
    }
    
    @Test("playerScoreSortedByTotal sorts correctly")
    func sortPlayersByTotal() {
        let tournament = Tournament(combineDoubles: .byRating)
        
        let playerA = Player(name: "Alice", rating: 3.0)
        let playerB = Player(name: "Bob", rating: 3.0)
        let playerC = Player(name: "Charlie", rating: 3.0)
        
        let scoreA = PlayerScore(player: playerA)
        scoreA.score = [4, 0, 4, 4]  // Total: 12
        
        let scoreB = PlayerScore(player: playerB)
        scoreB.score = [4, 4, 4, 4]  // Total: 16
        
        let scoreC = PlayerScore(player: playerC)
        scoreC.score = [4, 4, 0, 4]  // Total: 12
        
        tournament.playerScore = [scoreA, scoreB, scoreC]
        
        let sorted = tournament.playerScoreSortedByTotal
        
        #expect(sorted[0].total == 16)
        #expect(sorted[1].total == 12)
        #expect(sorted[2].total == 12)
    }
    
    @Test("teams are combined correctly")
    @MainActor
    func testTournamentsCreation() {
        for playerCount in [8, 12] {
            for combineDoubles in CombineDoublesType.allCases {
                testTournament(playerCount, combineDoubles)
            }
        }
    }
    
    @MainActor
    func testTournament(_ playerCount: Int, _ combineDoubles: CombineDoublesType) {
        // create new modelContainer for each test run to keep tests isolated
        let modelContainer = Blind.modelContainer(isStoredInMemoryOnly: true)
        let context = modelContainer.mainContext

        let mock = mockTournament(playerCount: playerCount, combineDoubles: combineDoubles, modelContext: context)
        #expect(mock.tournament.combineDoubles == combineDoubles)
        #expect(mock.tournament.isFirstMatchPlayed == false)
        #expect(mock.tournament.plays.count == 1)
        #expect(mock.tournament.playerScore.count == playerCount)
        
        // check each team consists of 1 strong and 1 weak player
        let playersSorted = (
            mock.tournament.plays.count == 1 || mock.tournament.combineDoubles == .byRating ?
            mock.tournament.playerScoreSortedByRating :
                mock.tournament.playerScoreSortedByTotal
        ).map { $0.player }
        let strongGroup = playersSorted[0 ..< playersSorted.count / 2]
        let weakGroup = playersSorted[playersSorted.count / 2 ..< playersSorted.count]
        let teams = mock.tournament.plays[0].courts.flatMap { $0.teams }
        for team in teams {
            #expect(team.players.count == 2)
            let p0IsStrong = strongGroup.contains(team.players[0])
            let p0IsWeak = weakGroup.contains(team.players[0])
            let p1IsStrong = strongGroup.contains(team.players[1])
            let p1IsWeak = weakGroup.contains(team.players[1])
            #expect((p0IsStrong && p1IsWeak) || (p1IsStrong && p0IsWeak))
        }
    }
}
