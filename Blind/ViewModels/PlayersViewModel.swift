//
//  PlayersViewModel.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import Foundation
import SwiftData
internal import Combine

@MainActor
class PlayersViewModel: ObservableObject {
    // Navigation callbacks
    var onCreatePlayer: (() -> Void)?
    var onPlayer: ((Player) -> Void)?
}
