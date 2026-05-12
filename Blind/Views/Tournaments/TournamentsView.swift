//
//  TournamentsView.swift
//  Blind
//
//  Created by Alex on 2/20/26.
//

import SwiftUI
import SwiftData

struct TournamentsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.editMode) private var editMode
    @Query(sort: \Tournament.createdAt, order: .reverse) var tournaments: [Tournament]

    @ObservedObject var viewModel: TournamentsViewModel
    
    var body: some View {
        Group {
            if tournaments.count == 0 {
                Text("TournamentsView.placeholder")
                    .frame(maxHeight: .infinity)
                    .foregroundStyle(.secondary)
            } else {
                List {
                    ForEach(tournaments) { tournament in
                        HStack {
                            if let winners = tournament.winners {
                                let date = tournament.createdAt.formatted(date: .abbreviated, time: .omitted)
                                let winnersStr = winners.map { $0.name }.joined(separator: ",")
                                Text("\(date) \(Text(winnersStr).bold())")
                            } else {
                                Text(tournament.createdAt, format: Date.FormatStyle(date: .numeric, time: .shortened))
                            }
                            Spacer()
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.onTournament?(TournamentViewModel(tournament, modelContext))
                        }
                    }
                    .onDelete { indexSet in
                        indexSet.forEach { modelContext.delete(tournaments[$0]) }
                        editMode?.wrappedValue = .inactive
                    }
                }
                .accessibilityIdentifier("tournaments")
                .environment(\.editMode, editMode)
            }
        }
        .toolbar {
            ToolbarItem {
                Button {
                    viewModel.onCreateTournament?()
                } label: {
                    Image(systemName: "plus")
                }
            }
            ToolbarItem {
                Button {
                    viewModel.onPlayers?()
                } label: {
                    Text("TournamentsView.players")
                }
                .accessibilityIdentifier("Players")
            }
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(tournaments[index])
            }
        }
    }
}

#Preview {
    TournamentsView(viewModel: TournamentsViewModel())
        .modelContainer(for: Tournament.self, inMemory: true)
}
