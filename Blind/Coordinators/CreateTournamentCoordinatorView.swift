//
//  CreateTournamentCoordinatorView.swift
//  Blind
//
//  Created by Alex on 3/12/26.
//

import SwiftUI
import SwiftData

struct CreateTournamentCoordinatorView: View {
    @Environment(\.modelContext) private var modelContext

    let appCoordinator: AppCoordinator
    @StateObject private var viewModel = CreateTournamentViewModel()

    var body: some View {
        CreateTournamentView(viewModel: viewModel)
            .onAppear {
                viewModel.onCreateTournament = { combineDoubles, selectedPlayers in
                    let tournament = Tournament(combineDoubles: combineDoubles)
                    let tournamentModel = TournamentViewModel(tournament, modelContext)
                    tournamentModel.addPlayers(players: selectedPlayers)
                    tournamentModel.addPlay()
                    modelContext.insert(tournament)
                    SignPoster(logger: .data).measure(try? modelContext.save(), name: "Saving tournament")
                    appCoordinator.replace(with: AppRoute.tournament(tournamentModel))
                }
            }
    }
}
