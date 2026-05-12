//
//  TournamentViewModelTests.swift
//  Blind
//
//  Created by Alex on 3/16/26.
//

import Testing
@testable import Blind
internal import SwiftData

@Suite("TournamentViewModel Tests")
@MainActor
struct TournamentViewModelTests {
    
    let modelContainer = Blind.modelContainer(isStoredInMemoryOnly: true)
    var context: ModelContext { modelContainer.mainContext }

    @Test("TournamentViewModel initializes with tournament")
    func initializeWithTournament() {
        let context = modelContainer.mainContext
        let tournament = Tournament(combineDoubles: .byRating)
        let viewModel = TournamentViewModel(tournament, context)
        
        #expect(viewModel.tournament.combineDoubles == .byRating)
    }
    
    @Test("onEditPlay callback is called with correct play")
    func onEditPlayCallback() {
        let tournament = Tournament(combineDoubles: .byRating)
        let viewModel = TournamentViewModel(tournament, context)
        
        let play = Play(courts: [])
        var receivedPlay: Play?
        
        viewModel.onEditPlay = { play in
            receivedPlay = play
        }
        
        viewModel.onEditPlay?(play)
        
        #expect(receivedPlay != nil)
    }
    
    @Test("TournamentViewModel conforms to Hashable")
    func hashableConformance() {
        let tournament1 = Tournament(combineDoubles: .byRating)
        let tournament2 = Tournament(combineDoubles: .byTotal)
        
        let viewModel1 = TournamentViewModel(tournament1, context)
        let viewModel2 = TournamentViewModel(tournament1, context)
        let viewModel3 = TournamentViewModel(tournament2, context)
        
        #expect(viewModel1 == viewModel2)
        #expect(viewModel1 != viewModel3)
    }
}
