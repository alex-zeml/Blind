//
//  PlayersCoordinatorView.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import SwiftUI

struct PlayersCoordinatorView: View {
    let appCoordinator: AppCoordinator
    @StateObject private var viewModel = PlayersViewModel()
    
    var body: some View {
        PlayersView(viewModel: viewModel)
            .onAppear {
                viewModel.onCreatePlayer = {
                    appCoordinator.push(AppRoute.createPlayer)
                }
                viewModel.onPlayer = { player in
                    appCoordinator.push(AppRoute.player(player))
                }
            }
    }
}
