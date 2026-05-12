//
//  NavigationFlowTests.swift
//  Blind
//
//  Created by Alex on 3/16/26.
//

@testable import Blind
import Testing
internal import SwiftUI
internal import SwiftData

@Suite("Navigation Flow Integration Tests")
@MainActor
struct NavigationFlowTests {
    
    let modelContainer = Blind.modelContainer(isStoredInMemoryOnly: true)
    var context: ModelContext { modelContainer.mainContext }

    @Test("Create player flow navigates correctly")
    func createPlayerFlow() {
        let coordinator = AppCoordinator()
        
        // Start
        #expect(coordinator.path.count == 0)
        
        // Navigate to create player
        coordinator.push(.createPlayer)
        #expect(coordinator.path.count == 1)
        
        // After save, should pop back
        coordinator.pop()
        #expect(coordinator.path.count == 0)
    }
    
    @Test("Tournament detail flow navigates correctly")
    func tournamentDetailFlow() {
        let coordinator = AppCoordinator()
        let tournament = Tournament(combineDoubles: .byRating)
        let viewModel = TournamentViewModel(tournament, context)
        
        // Navigate to tournament
        coordinator.push(.tournament(viewModel))
        #expect(coordinator.path.count == 1)
        
        // Navigate to edit play
        let play = Play(courts: [])
        coordinator.push(.editPlay(play))
        #expect(coordinator.path.count == 2)
        
        // Pop back to tournament
        coordinator.pop()
        #expect(coordinator.path.count == 1)
    }
    
    @Test("Create tournament replaces route correctly")
    func createTournamentReplace() {
        let coordinator = AppCoordinator()
        
        // Go to create tournament
        coordinator.push(.createTournament)
        #expect(coordinator.path.count == 1)
        
        // After creation, replace with tournament detail
        let tournament = Tournament(combineDoubles: .byRating)
        let viewModel = TournamentViewModel(tournament, context)
        coordinator.replace(with: .tournament(viewModel))
        
        #expect(coordinator.path.count == 1)
    }
}
