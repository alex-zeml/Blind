//
//  PlayerView.swift
//  Blind
//
//  Created by Alex on 2/20/26.
//

import SwiftUI
import SwiftData

struct PlayerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Player.name) var players: [Player]
    
    @ObservedObject var viewModel: PlayerViewModel
    
    var body: some View {
        Form {
            Section {
                HStack {
                    TextField("PlayerView.name", text: $viewModel.name)
                        .textFieldStyle(.roundedBorder)
                        .padding()
                        .onChange(of: viewModel.name) {
                            viewModel.validateName(existingPlayers: players)
                        }
                        .accessibilityIdentifier("name")
                    if let error = viewModel.nameError {
                        Text(error).foregroundColor(.red).font(.caption)
                            .padding()
                    }
                }
                HStack {
                    TextField("PlayerView.ratingPlaceholder", value: $viewModel.rating, format: .number)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                        .padding()
                        .onChange(of: viewModel.rating) {
                            viewModel.validateRating()
                        }
                        .accessibilityIdentifier("rating")
                    if let error = viewModel.ratingError {
                        Text(error).foregroundColor(.red).font(.caption)
                            .padding()
                    }
                }
                Button {
                    viewModel.savePlayer(modelContext: modelContext)
                } label: {
                    Text("button.save")
                        .frame(maxWidth: .infinity)
                }
                .padding()
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(!viewModel.isValid(existingPlayers: players))
                .accessibilityIdentifier("Save")
            }
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets())
        }
        .listStyle(.plain)
    }
}

#Preview {
    PlayerView(viewModel: PlayerViewModel(player: nil))
        .modelContainer(for: Tournament.self, inMemory: true)
}
