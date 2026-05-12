//
//  CourtViewTests.swift
//  Blind
//
//  Created by Alex on 3/16/26.
//

@testable import Blind
import Testing
internal import SwiftData

@Suite("CourtView Tests")
@MainActor
struct CourtViewTests {
    
    let modelContainer = Blind.modelContainer(isStoredInMemoryOnly: true)
    var context: ModelContext { modelContainer.mainContext }

    // MARK: - View Initialization Tests
    
    @Test("CourtView initializes with court")
    func initializeView() {
        let court = mockCourt()
        let view = CourtView(court: court, courtNum: 0, playNum: 0) { _ in }
        
        #expect(view.court === court)
        #expect(view.courtNum == 0)
        #expect(view.playNum == 0)
        #expect(view.onEditPlay != nil)
    }
    
    // MARK: - Court Structure Tests
    
    @Test("Mock court has correct structure")
    func mockCourtStructure() {
        let court = mockCourt()
        
        #expect(court.teams.count == 2)
        #expect(court.teams[0].players.count == 2)
        #expect(court.teams[1].players.count == 2)
    }
    
    // MARK: - Score Range Tests
    
    @Test("Score range for 8-player tournament")
    func scoreRangeEightPlayers() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let court = viewModel.tournament.plays[0].courts[0]
        let view = CourtView(court: court, courtNum: 0, playNum: 0)
        
        #expect(view.scoreRange == 0...4)
    }
    
    // MARK: - Score Setting Tests
    
    @Test("Setting score updates player scores")
    func setScoreUpdatesPlayers() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let court = viewModel.tournament.plays[0].courts[0]
        let view = CourtView(court: court, courtNum: 0, playNum: 0)
        
        // Get the players on team 0
        let team0Players = court.teams[0].players
        
        // Set score for team 0
        view.setScore(teamNum: 0, score: 4)
        
        // Verify team 0 players got score 4
        for player in team0Players {
            let playerScore = viewModel.tournament.playerScore.first { $0.player === player }
            #expect(playerScore?.score[0] == 4)
        }
    }
    
    @Test("Setting score for losing team sets winning team to 4")
    func setScoreUpdatesLosingTeam() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let court = viewModel.tournament.plays[0].courts[0]
        let view = CourtView(court: court, courtNum: 0, playNum: 0)
        
        // Get the players on both teams
        let team0Players = court.teams[0].players
        let team1Players = court.teams[1].players
        
        // Set score for team 0 (looses with 0 points)
        view.setScore(teamNum: 0, score: 0)
        
        // Verify team 0 got 0 and team 1 got 4
        for player in team0Players {
            let playerScore = viewModel.tournament.playerScore.first { $0.player === player }
            #expect(playerScore?.score[0] == 0)
        }
        
        for player in team1Players {
            let playerScore = viewModel.tournament.playerScore.first { $0.player === player }
            #expect(playerScore?.score[0] == 4)
        }
    }
    
    @Test("Setting score for team 1")
    func setScoreTeam1() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let court = viewModel.tournament.plays[0].courts[0]
        let view = CourtView(court: court, courtNum: 0, playNum: 0)
        
        // Get the players on both teams
        let team0Players = court.teams[0].players
        let team1Players = court.teams[1].players

        // Set score for team 1
        view.setScore(teamNum: 1, score: 2)
        
        // Verify team 1 players got score 2, team 0 got score 4
        for player in team1Players {
            let playerScore = viewModel.tournament.playerScore.first { $0.player === player }
            #expect(playerScore?.score[0] == 2)
        }
        
        for player in team0Players {
            let playerScore = viewModel.tournament.playerScore.first { $0.player === player }
            #expect(playerScore?.score[0] == 4)
        }
    }
    
    // MARK: - Edit Play Callback Tests
    
    @Test("Edit play callback invoked correctly")
    func editPlayCallbackInvoked() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let play = viewModel.tournament.plays[0]
        let court = play.courts[0]
        
        var callbackInvoked = false
        var playFromCallback: Play?
        
        let view = CourtView(court: court, courtNum: 0, playNum: 0) { play in
            callbackInvoked = true
            playFromCallback = play
        }
        
        // Simulate button tap
        view.onEditPlay?(play)
        
        #expect(callbackInvoked)
        #expect(playFromCallback === play)
    }
    
    // MARK: - Multiple Courts Tests
    
    @Test("Multiple courts in same play")
    func multipleCourtsSamePlay() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let play = viewModel.tournament.plays[0]
        
        #expect(play.courts.count == 2)
        
        // Create views for each court
        let view1 = CourtView(court: play.courts[0], courtNum: 0, playNum: 0)
        let view2 = CourtView(court: play.courts[1], courtNum: 1, playNum: 0)
        
        #expect(view1.courtNum == 0)
        #expect(view2.courtNum == 1)
        #expect(view1.playNum == 0)
        #expect(view2.playNum == 0)
    }
}
