//
//  TournamentCoordinatorView.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import SwiftUI

struct TournamentCoordinatorView: View {
    let appCoordinator: AppCoordinator
    @ObservedObject var viewModel: TournamentViewModel
    
    var body: some View {
        TournamentView(viewModel: viewModel)
            .onAppear {
                viewModel.onEditPlay = { play in
                    appCoordinator.push(AppRoute.editPlay(play))
                }
            }
    }
}
