//
//  CourtView.swift
//  Blind
//
//  Created by Alex on 2/22/26.
//

import SwiftUI

struct CourtView: View {
    var court: Court
    var courtNum: Int
    var playNum: Int
    var onEditPlay: ((Play) -> Void)?
    
    var scoreRange: ClosedRange<Int> {
        0...(court.play?.tournament?.playerScore.count == TournamentType.four.rawValue ? 7 : 4)
    }
    
    init(court: Court, courtNum: Int, playNum: Int, onEditPlay: ((Play) -> Void)? = nil) {
        self.court = court
        self.courtNum = courtNum
        self.playNum = playNum
        self.onEditPlay = onEditPlay
    }
    
    @State private var team0Score: String = ""
    @State private var team1Score: String = ""

    var body: some View {
        VStack {
            if court.teams.count == 2 && court.teams[0].players.count == 2 && court.teams[1].players.count == 2 {
                if let play = court.play {
                    Button {
                        onEditPlay?(play)
                    } label: {
                        Text("CourtView.court \(courtNum + 1)")
                    }
                    HStack {
                        TeamView(team: court.teams[0], teamNum: 0, scoreRange: scoreRange, score: team0Score, setScore: setScore)
                        Text("vs.")
                            .foregroundColor(.gray).font(.caption)
                        TeamView(team: court.teams[1], teamNum: 1, scoreRange: scoreRange, score: team1Score, setScore: setScore)
                    }
                    .padding()
                }
            }
        }
        .onAppear() {
            updateTeamsScore()
        }
    }
    
    func updateTeamsScore() {
        guard court.teams.count == 2, court.teams[0].players.count == 2, court.teams[1].players.count == 2 else { return }
        let t0Score = court.play?.tournament?.playerScore.first(where: { $0.player.name == court.teams[0].players[0].name})
        self.team0Score = (t0Score != nil) ? "\(t0Score!.score[playNum])" : ""
        let t1Score = court.play?.tournament?.playerScore.first(where: { $0.player.name == court.teams[1].players[0].name})
        self.team1Score = (t1Score != nil) ? "\(t1Score!.score[playNum])" : ""
    }
    
    func setScore(teamNum: Int, score: Int) {
        for tn in [teamNum, 1-teamNum] {
            for playerNum in 0...1 {
                if let playerScore = court.play?.tournament?.playerScore.first(where: { $0.player.name == court.teams[tn].players[playerNum].name}),
                   tn == teamNum || playerScore.score[playNum] == 0 {
                    playerScore.setScore(score: tn == teamNum ? score : 4, for: playNum)
                }
            }
        }
        updateTeamsScore()
    }
}

#Preview {
    CourtView(court: mockCourt(), courtNum: 0, playNum: 0)
}
