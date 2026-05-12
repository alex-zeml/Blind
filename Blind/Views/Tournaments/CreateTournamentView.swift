//
//  CreateTournamentView.swift
//  Blind
//
//  Created by Alex on 2/20/26.
//

import SwiftUI
import SwiftData

enum TournamentType: Int, CaseIterable {
    case four = 4
    case eight = 8
    case twelve = 12
}

enum CombineDoublesType: Int, Codable, CaseIterable {
    case byRating = 0
    case byTotal
}

struct CreateTournamentView: View {
    let viewModel: CreateTournamentViewModel
    @Query(sort: \Player.name) var players: [Player]

    @State private var type = TournamentType.eight
    @State private var combineDoubles = CombineDoublesType.byRating
    @State private var selectedPlayerIDs = Set<PersistentIdentifier>()
    @State private var editMode: EditMode = .active
    private var selectedPlayers: Set<Player> {
        Set(players.filter({ selectedPlayerIDs.contains($0.persistentModelID) }))
    }
    private var isPlayersNumberValid: Bool {
        selectedPlayers.count == type.rawValue
    }

    var body: some View {
        VStack {
            Text("CreateTournamentView.players")
            Picker("CreateTournamentView.players", selection: $type) {
                ForEach(TournamentType.allCases, id:\.self) { type in
                    Text(String(type.rawValue)).tag(type)
                }
            }
            .padding()
            .pickerStyle(.segmented)
            Text("CreateTournamentView.combineDoubles")
            Picker("CreateTournamentView.combineDoubles", selection: $combineDoubles) {
                Text("CreateTournamentView.combineDoubles.byRating").tag(CombineDoublesType.byRating)
                Text("CreateTournamentView.combineDoubles.byTotal").tag(CombineDoublesType.byTotal)
            }
            .padding()
            .pickerStyle(.segmented)
            List(players, id: \.persistentModelID, selection: $selectedPlayerIDs) { player in
                PlayerName(player)
            }
            .environment(\.editMode, $editMode)
            Button {
                viewModel.onCreateTournament?(combineDoubles, selectedPlayers)
            } label: {
                Text("button.create")
                    .frame(maxWidth: .infinity)
            }
            .padding()
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!isPlayersNumberValid)
        }
        .toolbar {
            ToolbarItem {
                NavigationLink(value: AppRoute.createPlayer) {
                    Image(systemName: "plus")
                }
            }
        }
        .onAppear() {
            #if DEBUG
            if players.count == 8 {
                selectedPlayerIDs = Set(players.map { $0.persistentModelID })
            }
            #endif
        }
    }
}

#Preview {
    CreateTournamentView(viewModel: CreateTournamentViewModel())
        .modelContainer(for: Tournament.self, inMemory: true)
}
