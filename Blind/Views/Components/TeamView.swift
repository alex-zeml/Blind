//
//  TeamView.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import SwiftUI

struct TeamView: View {
    var team: Team
    var teamNum: Int
    var scoreRange: ClosedRange<Int>
    var score: String
    var setScore: (Int, Int) -> ()
    
    var body: some View {
        VStack {
            Menu {
                ForEach(Array(scoreRange), id:\.self) { score in
                    Button("\(score)") {
                        setScore(teamNum, score)
                    }
                }
            } label: {
                VStack {
                    PlayerName(team.players[0], withRating: false)
                    PlayerName(team.players[1], withRating: false)
                    Text(score)
                }
                .padding(.vertical)
                .frame(maxWidth: .infinity, alignment: .center)
                .roundedBorder(.blue)
            }
            .foregroundStyle(.primary)
        }
    }
}
