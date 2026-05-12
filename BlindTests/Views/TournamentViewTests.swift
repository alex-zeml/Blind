//
//  TournamentViewTests.swift
//  Blind
//
//  Created by Alex on 3/16/26.
//

@testable import Blind
import Testing
internal import SwiftData

@Suite("TournamentView Tests")
@MainActor
struct TournamentViewTests {
    
    let modelContainer = Blind.modelContainer(isStoredInMemoryOnly: true)
    var context: ModelContext { modelContainer.mainContext }

    // MARK: - View Initialization Tests
    
    @Test("TournamentView initializes with view model")
    func initializeView() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let view = TournamentView(viewModel: viewModel)
        
        #expect(view.viewModel.tournament === viewModel.tournament)
        #expect(view.tournament === viewModel.tournament)
    }
    
    @Test("TournamentView has correct initial state")
    func initialState() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let view = TournamentView(viewModel: viewModel)
        
        // Test that tournament is set up correctly
        #expect(view.tournament.playerScore.count == 8)
        #expect(view.tournament.plays.count == 1)
    }
    
    // MARK: - View Model Integration Tests
    
    @Test("Adding play updates tournament")
    func addPlayIntegration() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let initialPlayCount = viewModel.tournament.plays.count
        
        viewModel.addPlay()
        
        #expect(viewModel.tournament.plays.count == initialPlayCount + 1)
    }
    
    @Test("Adding players updates player scores")
    func addPlayersIntegration() {
        let tournament = Tournament(combineDoubles: .byRating)
        let viewModel = TournamentViewModel(tournament, context)
        let players = Set(mockPlayers(count: 12))
        
        viewModel.addPlayers(players: players)
        
        #expect(viewModel.tournament.playerScore.count == 12)
        
        // Verify each player has a corresponding score
        for player in players {
            let hasScore = viewModel.tournament.playerScore.contains { $0.player === player }
            #expect(hasScore)
        }
    }
    
    // MARK: - Tournament Play Tests
    
    @Test("Tournament with 4 players creates 1 court")
    func fourPlayersTournament() {
        let viewModel = mockTournament(playerCount: 4, modelContext: context)
        
        #expect(viewModel.tournament.plays.count == 1)
        #expect(viewModel.tournament.plays[0].courts.count == 1)
    }
    
    @Test("Tournament with 8 players creates 2 courts")
    func eightPlayersTournament() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        
        #expect(viewModel.tournament.plays.count == 1)
        #expect(viewModel.tournament.plays[0].courts.count == 2)
    }
    
    @Test("Tournament with 12 players creates 3 courts")
    func twelvePlayersTournament() {
        let viewModel = mockTournament(playerCount: 12, modelContext: context)
        
        #expect(viewModel.tournament.plays.count == 1)
        #expect(viewModel.tournament.plays[0].courts.count == 3)
    }
    
    // MARK: - Team Composition Tests
    
    @Test("Each court has exactly 2 teams")
    func courtTeamCount() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        
        for play in viewModel.tournament.plays {
            for court in play.courts {
                #expect(court.teams.count == 2)
            }
        }
    }
    
    @Test("Each team has exactly 2 players")
    func teamPlayerCount() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        
        for play in viewModel.tournament.plays {
            for court in play.courts {
                for team in court.teams {
                    #expect(team.players.count == 2)
                }
            }
        }
    }
    
    @Test("All players appear exactly once per play")
    func allPlayersAppearOnce() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        
        for play in viewModel.tournament.plays {
            let playersInPlay = play.courts.flatMap { $0.teams.flatMap { $0.players } }
            
            // Check count matches
            #expect(playersInPlay.count == 8)
            
            // Check each player appears once
            let playerSet = Set(playersInPlay.map { $0.persistentModelID })
            #expect(playerSet.count == 8)
        }
    }
    
    // MARK: - Score Management Tests
    
    @Test("Player scores initialize to zero")
    func initialScoresAreZero() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        
        for playerScore in viewModel.tournament.playerScore {
            #expect(playerScore.score == [0, 0, 0, 0])
            #expect(playerScore.total == 0)
        }
    }
    
    @Test("Setting score updates player total")
    func settingScoreUpdatesTotal() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        let playerScore = viewModel.tournament.playerScore[0]
        
        playerScore.setScore(score: 4, for: 0)
        #expect(playerScore.score[0] == 4)
        #expect(playerScore.total == 4)
        
        playerScore.setScore(score: 2, for: 1)
        #expect(playerScore.score[1] == 2)
        #expect(playerScore.total == 6)
    }
    
    @Test("Multiple plays extend score arrays")
    func multiplePlayScores() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        
        // Add more plays
        viewModel.addPlay()
        viewModel.addPlay()
        viewModel.addPlay()
        viewModel.addPlay() // 5 plays total
        
        // After 5+ plays, scores should expand
        for playerScore in viewModel.tournament.playerScore {
            #expect(playerScore.score.count == 5)
        }
    }
    
    // MARK: - Navigation Callback Tests
    
    @Test("onEditPlay callback is invoked")
    func editPlayCallback() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        var callbackInvoked = false
        var playFromCallback: Play?
        
        viewModel.onEditPlay = { play in
            callbackInvoked = true
            playFromCallback = play
        }
        
        let testPlay = viewModel.tournament.plays[0]
        viewModel.onEditPlay?(testPlay)
        
        #expect(callbackInvoked)
        #expect(playFromCallback === testPlay)
    }
    
    // MARK: - Tournament State Tests
    
    @Test("Tournament not over with less than 4 plays")
    func tournamentNotOverEarly() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        
        #expect(viewModel.tournament.isOver == false)
        #expect(viewModel.tournament.winners == nil)
    }
    
    @Test("Tournament can complete with 4 plays and scores")
    func tournamentCanComplete() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        
        // Add plays to reach 4
        viewModel.addPlay()
        viewModel.addPlay()
        viewModel.addPlay()
        
        #expect(viewModel.tournament.plays.count == 4)
        
        // Set some scores
        for playerScore in viewModel.tournament.playerScore {
            playerScore.setScore(score: 4, for: 0)
            playerScore.setScore(score: 3, for: 1)
            playerScore.setScore(score: 2, for: 2)
            playerScore.setScore(score: 1, for: 3)
        }
        
        #expect(viewModel.tournament.isOver == true)
    }
    
    @Test("First match played status updates correctly")
    func firstMatchPlayedStatus() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        
        #expect(viewModel.tournament.isFirstMatchPlayed == false)
        
        // Set a score for the first play
        viewModel.tournament.playerScore[0].setScore(score: 4, for: 0)
        
        #expect(viewModel.tournament.isFirstMatchPlayed == true)
    }
    
    // MARK: - Grading System Tests
    
    @Test("Setup grades with insufficient plays")
    func gradesWithInsufficientPlays() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        
        // Only 1 play, need at least 3
        viewModel.setupGrades()
        
        #expect(viewModel.playerGrade(viewModel.tournament.playerScore[0]) == nil)
    }
    
    @Test("Setup grades with completed tournament")
    func gradesWithCompletedTournament() {
        let viewModel = mockTournament(playerCount: 8, modelContext: context)
        
        // Add plays to reach 4
        viewModel.addPlay()
        viewModel.addPlay()
        viewModel.addPlay()
        
        // Set different scores for each player
        let scores = [[4, 4, 4, 4], [4, 4, 4, 0], [4, 4, 0, 0], [4, 0, 0, 0], 
                      [0, 0, 0, 0], [2, 2, 2, 2], [3, 3, 3, 3], [4, 4, 3, 3]]
        
        for (index, playerScore) in viewModel.tournament.playerScore.enumerated() {
            if index < scores.count {
                playerScore.score = scores[index]
            }
        }
        
        viewModel.setupGrades()
        
        // Player with highest score should have a grade
        let topPlayer = viewModel.tournament.playerScoreSortedByTotal.first!
        let grade = viewModel.playerGrade(topPlayer)
        #expect(grade != nil)
    }
}
