//
//  TournamentView.swift
//  Blind
//
//  Created by Alex on 2/20/26.
//

import SwiftUI
import SwiftData

struct TournamentView: View {
    @ObservedObject var viewModel: TournamentViewModel
    var tournament: Tournament { viewModel.tournament }

    @State private var playNumToDelete: Int?
    
    init(viewModel: TournamentViewModel) {
        self.viewModel = viewModel
    }
        
    var body: some View {
        let _ = Self._printChanges()
        List {
            Section {
                PlayersGridView(viewModel)
            }
            ForEach(tournament.plays.indices, id:\.self) { index in
                let playNum = tournament.plays.count - index - 1
                let play = tournament.plays[playNum]
                Section {
                    ForEach(Array(play.courts.enumerated()), id:\.element.persistentModelID) { courtNum, court in
                        if !play.isDeleted {
                            CourtView(
                                court: court,
                                courtNum: courtNum,
                                playNum: playNum,
                                onEditPlay: { play in
                                    viewModel.onEditPlay?(play)
                                }
                            )
                        }
                    }
                } header: {
                    HStack{
                        Text("TournamentView.play \(playNum + 1)")
                        if playNum > 0 {
                            Spacer()
                            Button {
                                playNumToDelete = playNum
                            } label: {
                                Image(systemName: "xmark.circle")
                            }
                        }
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    viewModel.addPlay()
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .alert("TournamentView.deletePlay \((playNumToDelete ?? 0) + 1) ?", isPresented: .constant(playNumToDelete != nil)) {
            Button("button.delete", role: .destructive) {
                if let playNumToDelete {
                    viewModel.deletePlay(playNumToDelete)
                }
                playNumToDelete = nil
            }
            Button("button.cancel", role: .cancel) {
                playNumToDelete = nil
            }
        }
    }
}

#Preview {
    TournamentView(viewModel: mockTournament(playerCount: 8, modelContext: Blind.modelContainer(isStoredInMemoryOnly: true).mainContext))
}
