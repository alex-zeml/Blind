//
//  AppCoordinator.swift
//  Blind
//
//  Created by Alex on 2/24/26.
//

import Foundation
import SwiftUI
internal import Combine

enum AppRoute: Hashable {
    case createTournament
    case tournament(_ tournamentModel: TournamentViewModel)
    case createPlayer
    case player(_ player: Player)
    case players
    case editPlay(_ play: Play)
}

@MainActor
final class AppCoordinator: ObservableObject {
    @Published var path: NavigationPath = NavigationPath()
    
    func start() -> some View {
        AppCoordinatorView(coordinator: self)
    }
    
    func push(_ route: AppRoute) {
        path.append(route)
    }
    
    func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }
    
    func replace(with route: AppRoute) {
        if !path.isEmpty {
            path.removeLast()
        }
        path.append(route)
    }
    
    func popToRoot() {
        path.removeLast(path.count)
    }
}
