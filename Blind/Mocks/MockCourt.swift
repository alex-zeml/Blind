//
//  MockCourt.swift
//  Blind
//
//  Created by Alex on 2/26/26.
//

func mockCourt() -> Court {
    let players = mockPlayers(count: 4)
    let team0 = Team(players: Array(players[0...1]))
    let team1 = Team(players: Array(players[2...3]))
    return Court(teams: [team0, team1])
}
