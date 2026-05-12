//
//  MockTournament.swift
//  Blind
//
//  Created by Alex on 2/26/26.
//

import SwiftData

@MainActor
func mockTournament(playerCount: Int, combineDoubles: CombineDoublesType = .byRating, modelContext: ModelContext) -> TournamentViewModel {
    let players = Set(mockPlayers(count: playerCount))
    
    let tournament = Tournament(combineDoubles: combineDoubles)
    modelContext.insert(tournament)
    
    let tournamentModel = TournamentViewModel(tournament, modelContext)
    tournamentModel.addPlayers(players: players)
    tournamentModel.addPlay()
    
    // Save context to establish relationships
    try? modelContext.save()
    
    return tournamentModel
}


