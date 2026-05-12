//
//  TournamentsViewModel.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import Foundation
internal import Combine

@MainActor
class TournamentsViewModel: ObservableObject {
    // Navigation callbacks
    var onCreateTournament: (() -> Void)?
    var onTournament: ((TournamentViewModel) -> Void)?
    var onPlayers: (() -> Void)?
}
