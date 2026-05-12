//
//  EditPlayView.swift
//  Blind
//
//  Created by Alex on 3/6/26.
//

import SwiftUI
import SwiftData

struct EditPlayView: View {
    @State private var editMode = EditMode.active
    var play: Play
    
    var body: some View {
        let allPlayers = play.courts.flatMap { $0.teams.flatMap { $0.players } }
        List {
            ForEach(Array(allPlayers.enumerated()), id:\.element.persistentModelID) { playerNum, player in
                PlayerName(player)
                    .listRowSeparator(playerNum % 2 == 0 ? .hidden : .visible)
            }
            .onMove { from, to in
                guard let fromIndex = from.first else { return }
                let toIndex = to < fromIndex ? to : to - 1
                let fromCourt = fromIndex / 4
                let fromTeam = fromIndex % 4 / 2
                let fromPlayer = fromIndex % 2
                let toCourt = toIndex / 4
                let toTeam = toIndex % 4 / 2
                let toPlayer = toIndex % 2
                guard fromCourt != toCourt || fromTeam != toTeam else { return }
                let player1 = play.courts[fromCourt].teams[fromTeam].players.remove(at: fromPlayer)
                let player2 = play.courts[toCourt].teams[toTeam].players.remove(at: toPlayer)
                play.courts[fromCourt].teams[fromTeam].players.append(player2)
                play.courts[toCourt].teams[toTeam].players.append(player1)
            }
        }
        .environment(\.editMode, $editMode)
    }
}
