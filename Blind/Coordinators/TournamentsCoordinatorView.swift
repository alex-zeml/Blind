//
//  TournamentsCoordinatorView.swift
//  Blind
//
//  Created by Alex on 3/12/26.
//

import SwiftUI

struct TournamentsCoordinatorView: View {
    let appCoordinator: AppCoordinator
    @StateObject private var viewModel = TournamentsViewModel()

    var body: some View {
        TournamentsView(viewModel: viewModel)
            .onAppear {
                viewModel.onCreateTournament = {
                    appCoordinator.push(AppRoute.createTournament)
                }
                viewModel.onTournament = { tournamentModel in
                    appCoordinator.push(AppRoute.tournament(tournamentModel))
                }
                viewModel.onPlayers = {
                    appCoordinator.push(AppRoute.players)
                }
            }
    }
}
