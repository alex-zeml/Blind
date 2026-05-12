//
//  CreateTournamentViewModel.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import Foundation
import SwiftData
internal import Combine

@MainActor
class CreateTournamentViewModel: ObservableObject {
    // Navigation callbacks
    var onCreateTournament: ((CombineDoublesType, Set<Player>) -> Void)?
}
