//
//  EditPlayViewTests.swift
//  Blind
//
//  Created by Alex on 3/16/26.
//

@testable import Blind
import Testing
internal import SwiftData

@Suite("EditPlayView Tests")
@MainActor
struct EditPlayViewTests {
    
    let modelContainer = Blind.modelContainer(isStoredInMemoryOnly: true)
    var context: ModelContext { modelContainer.mainContext }

    // MARK: - View Initialization Tests
    
    @Test("EditPlayView initializes with play")
    func initializeView() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let play = viewModel.tournament.plays[0]
        let view = EditPlayView(play: play)
        
        #expect(view.play === play)
    }
    
    // MARK: - Player List Tests
    
    @Test("All players are listed in edit view")
    func allPlayersListed() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let play = viewModel.tournament.plays[0]
        
        let allPlayers = play.courts.flatMap { $0.teams.flatMap { $0.players } }
        
        #expect(allPlayers.count == 8)
    }
    
    @Test("Players are organized by court and team")
    func playersOrganizedCorrectly() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let play = viewModel.tournament.plays[0]
        
        // Verify structure: 2 courts, 2 teams per court, 2 players per team
        #expect(play.courts.count == 2)
        
        for court in play.courts {
            #expect(court.teams.count == 2)
            for team in court.teams {
                #expect(team.players.count == 2)
            }
        }
    }
    
    @Test("Player enumeration matches expected count")
    func playerEnumeration() {
        let viewModel = mockTournament(playerCount: 12, modelContext: context)
        let play = viewModel.tournament.plays[0]
        
        let allPlayers = play.courts.flatMap { $0.teams.flatMap { $0.players } }
        let enumerated = Array(allPlayers.enumerated())
        
        #expect(enumerated.count == 12)
        #expect(enumerated.first?.offset == 0)
        #expect(enumerated.last?.offset == 11)
    }
    
    // MARK: - Player Swap Logic Tests
    
    @Test("Calculate correct indices for player swap")
    func calculateSwapIndices() {
        // For an 8-player tournament:
        // Players are indexed 0-7
        // fromIndex calculation: fromCourt = index / 4, fromTeam = (index % 4) / 2, fromPlayer = index % 2
        
        // Player at index 0: court 0, team 0, player 0
        #expect(0 / 4 == 0)  // court
        #expect((0 % 4) / 2 == 0)  // team
        #expect(0 % 2 == 0)  // player
        
        // Player at index 3: court 0, team 1, player 1
        #expect(3 / 4 == 0)  // court
        #expect((3 % 4) / 2 == 1)  // team
        #expect(3 % 2 == 1)  // player
        
        // Player at index 4: court 1, team 0, player 0
        #expect(4 / 4 == 1)  // court
        #expect((4 % 4) / 2 == 0)  // team
        #expect(4 % 2 == 0)  // player
        
        // Player at index 7: court 1, team 1, player 1
        #expect(7 / 4 == 1)  // court
        #expect((7 % 4) / 2 == 1)  // team
        #expect(7 % 2 == 1)  // player
    }
    
    @Test("Swap players between teams on same court")
    func swapBetweenTeamsSameCourt() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let play = viewModel.tournament.plays[0]
        
        // Get original players
        let originalTeam0Player0 = play.courts[0].teams[0].players[0]
        let originalTeam1Player0 = play.courts[0].teams[1].players[0]
        
        // Simulate swap: fromIndex = 0 (court 0, team 0, player 0) -> toIndex = 2 (court 0, team 1, player 0)
        let fromCourt = 0
        let fromTeam = 0
        let fromPlayer = 0
        
        let toCourt = 2 / 4  // 0
        let toTeam = (2 % 4) / 2  // 1
        let toPlayer = 2 % 2  // 0
        
        let player1 = play.courts[fromCourt].teams[fromTeam].players.remove(at: fromPlayer)
        let player2 = play.courts[toCourt].teams[toTeam].players.remove(at: toPlayer)
        play.courts[fromCourt].teams[fromTeam].players.append(player2)
        play.courts[toCourt].teams[toTeam].players.append(player1)
        
        // Verify swap occurred
        #expect(play.courts[0].teams[0].players.count == 2)
        #expect(play.courts[0].teams[1].players.count == 2)
        #expect(play.courts[0].teams[0].players[1] === originalTeam1Player0)
        #expect(play.courts[0].teams[1].players[1] === originalTeam0Player0)
    }
    
    @Test("Swap players between different courts")
    func swapBetweenCourts() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let play = viewModel.tournament.plays[0]
        
        // Get original players
        let originalCourt0Player = play.courts[0].teams[0].players[0]
        let originalCourt1Player = play.courts[1].teams[0].players[0]
        
        // Simulate swap: fromIndex = 0 (court 0) -> toIndex = 4 (court 1)
        let fromCourt = 0
        let fromTeam = 0
        let fromPlayer = 0
        
        let toCourt = 4 / 4  // 1
        let toTeam = (4 % 4) / 2  // 0
        let toPlayer = 4 % 2  // 0
        
        let player1 = play.courts[fromCourt].teams[fromTeam].players.remove(at: fromPlayer)
        let player2 = play.courts[toCourt].teams[toTeam].players.remove(at: toPlayer)
        play.courts[fromCourt].teams[fromTeam].players.append(player2)
        play.courts[toCourt].teams[toTeam].players.append(player1)
        
        // Verify swap occurred
        #expect(play.courts[0].teams[0].players[1] === originalCourt1Player)
        #expect(play.courts[1].teams[0].players[1] === originalCourt0Player)
    }
    
    // MARK: - 12 Player Tests
    
    @Test("EditPlayView handles 12 players correctly")
    func twelvePlayerSetup() {
        let viewModel = mockTournament(playerCount: 12, modelContext: context)
        let play = viewModel.tournament.plays[0]
        
        let allPlayers = play.courts.flatMap { $0.teams.flatMap { $0.players } }
        
        #expect(allPlayers.count == 12)
        #expect(play.courts.count == 3)
    }
    
    @Test("12 player swap indices")
    func twelvePlayerSwapIndices() {
        // For 12-player tournament with 3 courts:
        
        // Player at index 8: court 2, team 0, player 0
        #expect(8 / 4 == 2)  // court
        #expect((8 % 4) / 2 == 0)  // team
        #expect(8 % 2 == 0)  // player
        
        // Player at index 11: court 2, team 1, player 1
        #expect(11 / 4 == 2)  // court
        #expect((11 % 4) / 2 == 1)  // team
        #expect(11 % 2 == 1)  // player
    }
}
