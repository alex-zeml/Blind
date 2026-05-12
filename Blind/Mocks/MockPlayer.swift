//
//  MockPlayer.swift
//  Blind
//
//  Created by Alex on 2/26/26.
//

func mockPlayer(playerNum: Int, rating: Float) -> Player {
    Player(name: "Player\(playerNum)", rating: rating)
}

func mockPlayers(count: Int) -> [Player] {
    Array(0..<count).enumerated().map {
        mockPlayer(playerNum: $0.element, rating: 3.5 + Float($0.offset) * 0.25)
    }
}
