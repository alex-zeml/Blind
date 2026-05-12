//
//  PlayersView.swift
//  Blind
//
//  Created by Alex on 3/2/26.
//

import SwiftUI
import SwiftData

struct PlayersView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Player.name) var players: [Player]
    
    @ObservedObject var viewModel: PlayersViewModel
    
    var body: some View {
        List {
            ForEach(players) { player in
                HStack {
                    PlayerName(player, withRating: true)
                    Spacer()
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.onPlayer?(player)
                }
            }
            .onDelete { indexSet in
                indexSet.forEach { modelContext.delete(players[$0]) }
            }
        }
        .accessibilityIdentifier("players")
        .toolbar {
            ToolbarItem {
                Button {
                    viewModel.onCreatePlayer?()
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityIdentifier("plus")
            }
        }
        .onAppear() {
            #if DEBUG
            if players.count == 0 {
                Array(1...8).forEach() {
                    let player = Player(name: "Player\($0)", rating: 3.5 + Float(Int.random(in: 0..<8)) * 0.25)
                    modelContext.insert(player)
                }
            }
            #endif
        }
    }
}
#Preview {
    PlayersView(viewModel: PlayersViewModel())
        .modelContainer(for: Player.self, inMemory: true)
}

