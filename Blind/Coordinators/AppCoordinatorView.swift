//
//  AppCoordinatorView.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import SwiftUI

struct AppCoordinatorView: View {
    @ObservedObject var coordinator: AppCoordinator
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            TournamentsCoordinatorView(appCoordinator: coordinator)
                .navigationDestination(for: AppRoute.self) { route in
                    destinationView(for: route)
                }
        }
    }
    
    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .createTournament:
            CreateTournamentCoordinatorView(appCoordinator: coordinator)
            
        case .tournament(let tournamentViewModel):
            TournamentCoordinatorView(appCoordinator: coordinator, viewModel: tournamentViewModel)
            
        case .createPlayer:
            PlayerCoordinatorView(appCoordinator: coordinator, player: nil)
            
        case .player(let player):
            PlayerCoordinatorView(appCoordinator: coordinator, player: player)
            
        case .players:
            PlayersCoordinatorView(appCoordinator: coordinator)
            
        case .editPlay(let play):
            EditPlayView(play: play)
        }
    }
}

#Preview {
    AppCoordinatorView(coordinator: AppCoordinator())
}
