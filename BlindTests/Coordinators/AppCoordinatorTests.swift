//
//  AppCoordinatorTests.swift
//  Blind
//
//  Created by Alex on 3/16/26.
//

@testable import Blind
import Testing
internal import SwiftUI
internal import SwiftData

@Suite("AppCoordinator Tests")
@MainActor
struct AppCoordinatorTests {
    
    let modelContainer = Blind.modelContainer(isStoredInMemoryOnly: true)
    var context: ModelContext { modelContainer.mainContext }
    
    @Test("AppCoordinator initializes with empty path")
    func initializeCoordinator() {
        let coordinator = AppCoordinator()
        
        #expect(coordinator.path.count == 0)
    }
    
    @Test("push adds route to path")
    func pushRoute() {
        let coordinator = AppCoordinator()
        
        coordinator.push(.createTournament)
        
        #expect(coordinator.path.count == 1)
    }
    
    @Test("pop removes last route")
    func popRoute() {
        let coordinator = AppCoordinator()
        coordinator.push(.createTournament)
        coordinator.push(.createPlayer)
        
        coordinator.pop()
        
        #expect(coordinator.path.count == 1)
    }
    
    @Test("pop on empty path does nothing")
    func popEmptyPath() {
        let coordinator = AppCoordinator()
        
        coordinator.pop()
        
        #expect(coordinator.path.count == 0)
    }
    
    @Test("replace replaces current route")
    func replaceRoute() {
        let coordinator = AppCoordinator()
        coordinator.push(.createTournament)
        
        let tournament = Tournament(combineDoubles: .byRating)
        let viewModel = TournamentViewModel(tournament, context)
        coordinator.replace(with: .tournament(viewModel))
        
        #expect(coordinator.path.count == 1)
    }
    
    @Test("popToRoot clears all routes")
    func popToRoot() {
        let coordinator = AppCoordinator()
        coordinator.push(.createTournament)
        coordinator.push(.createPlayer)
        coordinator.push(.players)
        
        coordinator.popToRoot()
        
        #expect(coordinator.path.count == 0)
    }
}
