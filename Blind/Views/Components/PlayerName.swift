//
//  PlayerName.swift
//  Blind
//
//  Created by Alex on 2/21/26.
//

import SwiftUI

struct PlayerName: View {
    var player: Player
    var withRating: Bool
    
    init(_ player: Player, withRating: Bool = false) {
        self.player = player
        self.withRating = withRating
    }
    
    var body: some View {
        HStack {
            Text(player.name)
                .foregroundStyle(.primary)
                .accessibilityIdentifier(player.name)
            if withRating {
                Text(player.ratingString)
                    .foregroundColor(.gray)
                    .font(.caption)
            }
        }
    }
}

#Preview {
    PlayerName(mockPlayer(playerNum: 0, rating: 4.25), withRating: true)
}
