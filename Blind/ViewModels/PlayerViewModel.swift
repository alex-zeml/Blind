//
//  PlayerViewModel.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import Foundation
import SwiftData
internal import Combine

@MainActor
class PlayerViewModel: ObservableObject {
    let player: Player?
    
    @Published var name: String
    @Published var rating: Float?
    @Published var nameError: String?
    @Published var ratingError: String?
    
    // Navigation callbacks
    var onSaved: (() -> Void)?
    
    init(player: Player? = nil) {
        self.player = player
        self.name = player?.name ?? ""
        self.rating = player?.rating
    }
    
    func validateName(existingPlayers: [Player]) {
        let isUnique = !existingPlayers.contains(where: { 
            $0.name.lowercased() == name.lowercased() && $0.persistentModelID != player?.persistentModelID
        })
        
        if !name.isEmpty && !isUnique {
            nameError = String(localized: "PlayerView.playerAlreadyExists")
        } else {
            nameError = nil
        }
    }
    
    func validateRating() {
        if let rating = rating, rating.truncatingRemainder(dividingBy: 0.25) != 0 {
            ratingError = String(localized: "PlayerView.incorrectRating")
        } else {
            ratingError = nil
        }
    }
    
    func isValid(existingPlayers: [Player]) -> Bool {
        let isUnique = !existingPlayers.contains(where: { 
            $0.name.lowercased() == name.lowercased() && $0.persistentModelID != player?.persistentModelID
        })
        
        return !name.isEmpty &&
               isUnique &&
               rating?.truncatingRemainder(dividingBy: 0.25) == 0
    }
    
    func savePlayer(modelContext: ModelContext) {
        guard let rating else { return }
        
        if let player {
            // Update existing player
            player.name = name
            player.rating = rating
        } else {
            // Create new player
            let newPlayer = Player(name: name, rating: rating)
            modelContext.insert(newPlayer)
        }
        
        SignPoster(logger: .data).measure(try? modelContext.save(), name: "Saving player")
        onSaved?()
    }
}

