//
//  PlayerCoordinatorView.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import SwiftUI

struct PlayerCoordinatorView: View {
    let appCoordinator: AppCoordinator
    let player: Player?
    @StateObject private var viewModel: PlayerViewModel
    
    init(appCoordinator: AppCoordinator, player: Player?) {
        self.appCoordinator = appCoordinator
        self.player = player
        self._viewModel = StateObject(wrappedValue: PlayerViewModel(player: player))
    }
    
    var body: some View {
        PlayerView(viewModel: viewModel)
            .onAppear {
                viewModel.onSaved = {
                    appCoordinator.pop()
                }
            }
    }
}
